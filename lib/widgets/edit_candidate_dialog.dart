import 'package:flutter/material.dart';

class EditableCandidate {
  String name;
  String location;
  String qualification;
  String languages;
  String experience;
  String gender;
  String age;
  String status;
  String role;
  String uploadDate;
  String phone;
  String email;
  bool isUnlocked;

  EditableCandidate({
    required this.name,
    required this.location,
    required this.qualification,
    required this.languages,
    required this.experience,
    required this.gender,
    required this.age,
    required this.status,
    required this.role,
    required this.uploadDate,
    required this.phone,
    required this.email,
    required this.isUnlocked,
  });

  factory EditableCandidate.fromMap(Map<String, dynamic> map) {
    return EditableCandidate(
      name: map['name'] ?? '',
      location: map['location'] ?? '',
      qualification: map['qualification'] ?? '',
      languages: map['languages'] ?? '',
      experience: map['experience'] ?? '',
      gender: map['gender'] ?? '',
      status: map['status'] ?? '',
      age: map['age'] ?? '',
      role: map['role'] ?? '',
      uploadDate: map['uploadDate'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      isUnlocked: map['isUnlocked'] ?? false,
    );
  }
}

class EditCandidateDialog extends StatefulWidget {
  final EditableCandidate candidate;
  final void Function(EditableCandidate) onSave;

  const EditCandidateDialog({super.key, required this.candidate, required this.onSave});

  @override
  State<EditCandidateDialog> createState() => _EditCandidateDialogState();
}

class _EditCandidateDialogState extends State<EditCandidateDialog> {
  late EditableCandidate editable;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    editable = EditableCandidate(
      name: widget.candidate.name,
      location: widget.candidate.location,
      qualification: widget.candidate.qualification,
      languages: widget.candidate.languages,
      experience: widget.candidate.experience,
      gender: widget.candidate.gender,
      status: widget.candidate.status,
      age: widget.candidate.age,
      role: widget.candidate.role,
      uploadDate: widget.candidate.uploadDate,
      phone: widget.candidate.phone,
      email: widget.candidate.email,
      isUnlocked: widget.candidate.isUnlocked,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      backgroundColor: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
            minWidth: 320,
            maxWidth: 400,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.edit, color: Theme.of(context).colorScheme.primary, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    'Edit Candidate',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextField('Name', editable.name, (v) => setState(() => editable.name = v), isDark, icon: Icons.person),
                        _buildTextField('Role', editable.role, (v) => setState(() => editable.role = v), isDark, icon: Icons.work_outline),
                        _buildTextField('Location', editable.location, (v) => setState(() => editable.location = v), isDark, icon: Icons.location_on_outlined),
                        _buildTextField('Qualification', editable.qualification, (v) => setState(() => editable.qualification = v), isDark, icon: Icons.school),
                        _buildTextField('Languages', editable.languages, (v) => setState(() => editable.languages = v), isDark, icon: Icons.language),
                        _buildTextField('Experience', editable.experience, (v) => setState(() => editable.experience = v), isDark, icon: Icons.work),
                        _buildTextField('Gender', editable.gender, (v) => setState(() => editable.gender = v), isDark, icon: Icons.person_outline),
                        _buildTextField('Age', editable.age, (v) => setState(() => editable.age = v), isDark, icon: Icons.cake),
                        _buildTextField('Status', editable.status, (v) => setState(() => editable.status = v), isDark, icon: Icons.info_outline),
                        Padding(
  padding: const EdgeInsets.symmetric(vertical: 7.0),
  child: GestureDetector(
    onTap: () async {
      DateTime initialDate = DateTime.now();
      try {
        final parts = editable.uploadDate.split(' ');
        if (parts.length == 3) {
          // e.g. Fri 14 Jun
          final day = int.tryParse(parts[1]);
          final month = [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
          ].indexOf(parts[2]) + 1;
          if (day != null && month > 0) {
            initialDate = DateTime(DateTime.now().year, month, day);
          }
        }
      } catch (_) {}
      final picked = await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );
      if (picked != null) {
        setState(() {
          final weekday = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][picked.weekday - 1];
          final month = [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
          ][picked.month - 1];
          editable.uploadDate = '$weekday ${picked.day} $month';
        });
      }
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.blue.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            editable.uploadDate.isNotEmpty ? editable.uploadDate : 'Select Date',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: editable.uploadDate.isNotEmpty ? Colors.green : Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    ),
  ),
),
                        _buildTextField('Phone', editable.phone, (v) => setState(() => editable.phone = v), isDark, keyboardType: TextInputType.phone, icon: Icons.phone),
                        _buildTextField('Email', editable.email, (v) => setState(() => editable.email = v), isDark, keyboardType: TextInputType.emailAddress, icon: Icons.email_outlined),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).textTheme.bodyMedium?.color,
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        widget.onSave(editable);
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String initialValue, ValueChanged<String> onChanged, bool isDark, {TextInputType keyboardType = TextInputType.text, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.0),
      child: TextFormField(
        initialValue: initialValue,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: Theme.of(context).textTheme.bodyMedium,
          prefixIcon: icon != null ? Icon(icon, color: Theme.of(context).colorScheme.primary) : null,
          filled: true,
          fillColor: isDark ? Colors.white10 : Colors.blue.withOpacity(0.06),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        ),
        keyboardType: keyboardType,
        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
        onChanged: onChanged,
      ),
    );
  }
}
