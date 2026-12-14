import 'package:material_ui/material_ui.dart';

import '../models/mandi.dart';

// One form used for both "Add" (POST) and "Edit" (PUT).
class MandiFormPage extends StatefulWidget {
  const MandiFormPage({super.key, this.mandi, this.lat, this.lng});

  final Mandi? mandi; // null = new mandi
  final double? lat; // pre-filled from a long press on the map
  final double? lng;

  @override
  State<MandiFormPage> createState() => _MandiFormPageState();
}

class _MandiFormPageState extends State<MandiFormPage> {
  static const List<String> crops = [
    'Wheat',
    'Rice',
    'Cotton',
    'Sugarcane',
    'Maize',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _city;
  late final TextEditingController _phone;
  late final TextEditingController _rate;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  late String _crop;
  late bool _openNow;

  bool get _isEditing => widget.mandi != null;

  @override
  void initState() {
    super.initState();
    final m = widget.mandi;
    _name = TextEditingController(text: m?.name ?? '');
    _city = TextEditingController(text: m?.city ?? '');
    _phone = TextEditingController(text: m?.phone ?? '');
    _rate = TextEditingController(
      text: m == null ? '' : m.ratePerMaund.toStringAsFixed(0),
    );
    _lat = TextEditingController(
      text: (m?.lat ?? widget.lat ?? 31.4504).toStringAsFixed(4),
    );
    _lng = TextEditingController(
      text: (m?.lng ?? widget.lng ?? 73.1350).toStringAsFixed(4),
    );
    _crop = crops.contains(m?.mainCrop) ? m!.mainCrop : 'Wheat';
    _openNow = m?.openNow ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _phone.dispose();
    _rate.dispose();
    _lat.dispose();
    _lng.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  String? _number(String? value) {
    if (value == null || double.tryParse(value.trim()) == null) {
      return 'Enter a number';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final result = Mandi(
      id: widget.mandi?.id ?? '',
      name: _name.text.trim(),
      city: _city.text.trim(),
      mainCrop: _crop,
      phone: _phone.text.trim(),
      ratePerMaund: double.parse(_rate.text.trim()),
      lat: double.parse(_lat.text.trim()),
      lng: double.parse(_lng.text.trim()),
      openNow: _openNow,
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit mandi (PUT)' : 'New mandi (POST)'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              validator: _required,
              decoration: const InputDecoration(
                labelText: 'Mandi name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _city,
              validator: _required,
              decoration: const InputDecoration(
                labelText: 'City',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _crop,
              items: crops
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) => setState(() => _crop = value ?? 'Wheat'),
              decoration: const InputDecoration(
                labelText: 'Main crop',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _rate,
                    validator: _number,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Rate per maund (Rs.)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _phone,
                    validator: _required,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lat,
                    validator: _number,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _lng,
                    validator: _number,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Open now'),
              value: _openNow,
              onChanged: (value) => setState(() => _openNow = value),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Update mandi' : 'Create mandi'),
            ),
          ],
        ),
      ),
    );
  }
}
