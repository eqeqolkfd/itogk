import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/pizza_form_cubit.dart';
import '../domain/usecases/pizza_usecases.dart';
import '../pizza_photo.dart';

class AddPizzaPage extends StatefulWidget {
  const AddPizzaPage({super.key});

  @override
  State<AddPizzaPage> createState() => _AddPizzaPageState();
}

class _AddPizzaPageState extends State<AddPizzaPage> {
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  PizzaFormCubit? _formCubit;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  Uint8List? _photoBytes;

  @override
  void initState() {
    super.initState();
    _formCubit = PizzaFormCubit(context.read<PizzaUseCases>());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _formCubit?.close();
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
    setState(() => _photoBytes = bytes);
  }

  void _removePhoto() => setState(() => _photoBytes = null);

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    if (_photoBytes == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Добавьте фото пиццы')));
      return;
    }
    final email = context.read<AuthCubit>().state.user?.email;
    if (email == null) return;

    await _formCubit!.create(
          name: _nameController.text,
          description: _descriptionController.text,
          priceRaw: _priceController.text,
          authorEmail: email,
          photoBase64: _photoBytes != null ? encodePizzaPhotoBase64(_photoBytes!) : null,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _formCubit!,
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
            appBar: AppBar(title: const Text('Добавить пиццу')),
            body: Center(
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 260),
                tween: Tween(begin: 0.97, end: 1),
                curve: Curves.easeOut,
                builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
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
                              label: const Text('Фото из галереи'),
                            ),
                          ),
                          if (_photoBytes != null)
                            IconButton(
                              onPressed: state.isLoading ? null : _removePhoto,
                              icon: const Icon(Icons.close),
                            ),
                        ],
                      ),
                      if (_photoBytes != null) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            _photoBytes!,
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
                          onPressed: state.isLoading ? null : _create,
                          child: Text(state.isLoading ? 'Сохранение...' : 'Добавить'),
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

