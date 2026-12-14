import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileForm extends StatefulWidget {
  final Function(String name, int age, String photoPath) onSubmit;
  final String? initialName;
  final int? initialAge;
  final String? initialPhotoPath;

  const ProfileForm({
    super.key,
    required this.onSubmit,
    this.initialName,
    this.initialAge,
    this.initialPhotoPath,
  });

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _ageController = TextEditingController(
      text: widget.initialAge?.toString() ?? '',
    );
    _photoPath = widget.initialPhotoPath;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _photoPath = picked.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickImage,
            child: CircleAvatar(
              radius: 50,
              backgroundImage:
                  _photoPath != null ? FileImage(File(_photoPath!)) : null,
              child:
                  _photoPath == null
                      ? const Icon(Icons.add_a_photo, size: 40)
                      : null,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
            validator:
                (value) => value!.isEmpty ? 'Please enter your name' : null,
          ),
          TextFormField(
            controller: _ageController,
            decoration: const InputDecoration(labelText: 'Age'),
            keyboardType: TextInputType.number,
            validator:
                (value) => value!.isEmpty ? 'Please enter your age' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                widget.onSubmit(
                  _nameController.text,
                  int.parse(_ageController.text),
                  _photoPath ?? '',
                );
              }
            },
            child: const Text('Save Details'),
          ),
        ],
      ),
    );
  }
}
