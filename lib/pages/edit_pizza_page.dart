import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../cubit/pizza_form_cubit.dart';
import '../domain/usecases/pizza_usecases.dart';
import '../models/pizza_item.dart';
import '../pizza_author.dart';
import '../pizza_photo.dart';

class EditPizzaPage extends StatefulWidget {
  const EditPizzaPage({super.key, required this.pizzaId});

  final String pizzaId;

  @override
  State<EditPizzaPage> createState() => _EditPizzaPageState();
}

class _EditPizzaPageState extends State<EditPizzaPage> {
  PizzaFormCubit? _cubit;
  final ImagePicker _picker = ImagePicker();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  String _authorEmail = '';
  PizzaItem? _loadedPizza;
  String _savedPhotoBase64 = '';
  Uint8List? _newPhotoBytes;
  bool _removePhoto = false;
  bool _accessDenied = false;

  @override
  void initState() {
    super.initState();
    _cubit = PizzaFormCubit(context.read<PizzaUseCases>());
    _load();
  }

  Future<void> _load() async {
    await _cubit!.load(widget.pizzaId);
    final data = _cubit!.state.initial;
    if (!mounted) return;

    if (data != null) {
      _loadedPizza = data;
      _nameController.text = data.name;
      _descriptionController.text = data.description;
      _priceController.text = data.price.toStringAsFixed(2);
      _authorEmail = data.authorEmail;
      _savedPhotoBase64 = data.photoBase64 ?? '';
    }
    final allowed = isPizzaAuthorEmail(_authorEmail, _auth.currentUser?.email);
    setState(() {
      _newPhotoBytes = null;
      _removePhoto = false;
      _accessDenied = data != null && !allowed;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _cubit?.close();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final x = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 40,
      maxWidth: 720,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (!mounted) return;
    setState(() {
      _newPhotoBytes = bytes;
      _removePhoto = false;
    });
  }

  void _clearPhoto() {
    setState(() {
      _newPhotoBytes = null;
      _removePhoto = true;
    });
  }

  Future<void> _save() async {
    if (_accessDenied || !_formKey.currentState!.validate()) return;
    if (_loadedPizza == null) return;

    final bool imageTouched = _removePhoto || _newPhotoBytes != null;
    final String? photoBase64 =
        _newPhotoBytes != null ? encodePizzaPhotoBase64(_newPhotoBytes!) : null;
    await _cubit!.update(
      source: _loadedPizza!,
      name: _nameController.text,
      description: _descriptionController.text,
      priceRaw: _priceController.text,
      photoBase64: photoBase64,
      imageChanged: imageTouched,
    );
  }

  Future<void> _delete() async {
    if (_accessDenied) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить пиццу?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (!mounted) return;

    await context.read<PizzaUseCases>().delete(widget.pizzaId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Пицца удалена')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final oldDecoded = !_removePhoto && _newPhotoBytes == null
        ? tryDecodePizzaPhotoBase64(_savedPhotoBase64)
        : null;

    return BlocProvider.value(
      value: _cubit!,
      child: BlocConsumer<PizzaFormCubit, PizzaFormState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!)));
            context.read<PizzaFormCubit>().clearMessages();
          } else if (state.success != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.success!)));
            context.read<PizzaFormCubit>().clearMessages();
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(_accessDenied ? 'Нет доступа' : 'Редактировать пиццу'),
              actions: [
                if (!_accessDenied)
                  IconButton(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete),
                  ),
              ],
            ),
            body: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _accessDenied
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Редактировать и удалять может только автор позиции.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : Center(
                        child: TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 260),
                          tween: Tween(begin: 0.97, end: 1),
                          curve: Curves.easeOut,
                          builder: (context, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                TextFormField(
                                  controller: _nameController,
                                  decoration: const InputDecoration(labelText: 'Название'),
                                  validator: (v) =>
                                      (v != null && v.trim().isNotEmpty) ? null : 'Укажи название',
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _descriptionController,
                                  decoration: const InputDecoration(labelText: 'Состав'),
                                  minLines: 3,
                                  maxLines: 6,
                                  validator: (v) =>
                                      (v != null && v.trim().isNotEmpty) ? null : 'Укажи состав',
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _priceController,
                                  decoration: const InputDecoration(labelText: 'Цена, ₽'),
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    final parsed = double.tryParse((v ?? '').replaceAll(',', '.'));
                                    if (parsed == null) return 'Укажи корректную цену';
                                    if (parsed <= 0) return 'Цена должна быть больше 0';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: state.isLoading ? null : _pickPhoto,
                                        icon: const Icon(Icons.add_photo_alternate_outlined),
                                        label: const Text('Другое фото'),
                                      ),
                                    ),
                                    if (oldDecoded != null || _newPhotoBytes != null)
                                      IconButton(
                                        onPressed: state.isLoading ? null : _clearPhoto,
                                        icon: const Icon(Icons.close),
                                      ),
                                  ],
                                ),
                                if (_newPhotoBytes != null) ...[
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.memory(
                                      _newPhotoBytes!,
                                      height: 140,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ] else if (oldDecoded != null) ...[
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.memory(
                                      oldDecoded,
                                      height: 140,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: state.isLoading ? null : _save,
                                    child: Text(state.isLoading ? 'Сохранение...' : 'Сохранить'),
                                  ),
                                ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
          );
        },
      ),
    );
  }
}

