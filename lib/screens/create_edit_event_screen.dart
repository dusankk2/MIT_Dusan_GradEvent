import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:prvaapk/consts/app_colors.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/models/event_model.dart';
import 'package:prvaapk/providers/auth_provider.dart';
import 'package:prvaapk/providers/category_provider.dart';
import 'package:prvaapk/providers/event_provider.dart';
import 'package:prvaapk/services/geoapify_service.dart';
import 'package:prvaapk/utils/date_formatter.dart';
import 'package:prvaapk/utils/validators.dart';
import 'package:prvaapk/widgets/address_autocomplete_field.dart';
import 'package:prvaapk/widgets/custom_button.dart';
import 'package:prvaapk/widgets/custom_text_field.dart';

/// Ekran za kreiranje novog ili izmenu postojeceg dogadjaja (CRUD).
class CreateEditEventScreen extends StatefulWidget {
  const CreateEditEventScreen({super.key, this.eventId});

  final String? eventId;

  bool get isEditing => eventId != null;

  @override
  State<CreateEditEventScreen> createState() => _CreateEditEventScreenState();
}

class _CreateEditEventScreenState extends State<CreateEditEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController(text: AppConstants.defaultCity);
  final _imageUrlController = TextEditingController();
  final _maxAttendeesController = TextEditingController();

  String? _selectedCategoryId;
  DateTime _selectedDateTime = DateTime.now().add(const Duration(days: 1));
  double _latitude = 45.2671;
  double _longitude = 19.8335;
  bool _isOutdoor = true;
  bool _isSubmitting = false;
  EventModel? _existingEvent;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initForm());
  }

  void _initForm() {
    final categoryProvider = context.read<CategoryProvider>();
    if (widget.isEditing) {
      final event = context.read<EventProvider>().findById(widget.eventId!);
      if (event != null) {
        _existingEvent = event;
        _titleController.text = event.title;
        _descriptionController.text = event.description;
        _addressController.text = event.address;
        _cityController.text = event.city;
        _imageUrlController.text = event.imageUrl ?? '';
        _maxAttendeesController.text = event.maxAttendees?.toString() ?? '';
        _selectedCategoryId = event.categoryId;
        _selectedDateTime = event.dateTime;
        _latitude = event.latitude;
        _longitude = event.longitude;
        _isOutdoor = event.isOutdoor;
        setState(() {});
        return;
      }
    }

    if (categoryProvider.categories.isNotEmpty) {
      setState(() {
        _selectedCategoryId = categoryProvider.categories.first.id;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _imageUrlController.dispose();
    _maxAttendeesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final initialDate = _selectedDateTime.isBefore(now)
        ? now
        : _selectedDateTime;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: widget.isEditing
          ? now.subtract(const Duration(days: 365))
          : now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izaberite kategoriju dogadjaja.')),
      );
      return;
    }

    if (!widget.isEditing && _selectedDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Datum i vreme dogadjaja moraju biti u buducnosti.'),
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    final eventProvider = context.read<EventProvider>();
    final category = categoryProvider.findById(_selectedCategoryId!);

    setState(() => _isSubmitting = true);

    final parsedMax = int.tryParse(_maxAttendeesController.text.trim());
    final imageUrl = _imageUrlController.text.trim().isEmpty
        ? AppConstants.eventCoverPresets.first
        : _imageUrlController.text.trim();

    if (widget.isEditing && _existingEvent != null) {
      final updatedEvent = _existingEvent!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        categoryId: _selectedCategoryId,
        categoryName: category?.name ?? _existingEvent!.categoryName,
        dateTime: _selectedDateTime,
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        imageUrl: imageUrl,
        maxAttendees: parsedMax,
        isOutdoor: _isOutdoor,
      );
      final res = await eventProvider.updateEvent(updatedEvent);
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (res != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dogadjaj je uspesno azuriran.')),
        );
        context.pop();
      }
      return;
    }

    final newEvent = EventModel(
      id: '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      categoryId: _selectedCategoryId!,
      categoryName: category?.name ?? 'Ostalo',
      dateTime: _selectedDateTime,
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      organizerId: auth.currentUser!.id,
      organizerName: auth.currentUser!.name,
      imageUrl: imageUrl,
      attendeeIds: [auth.currentUser!.id],
      maxAttendees: parsedMax,
      isOutdoor: _isOutdoor,
    );

    final created = await eventProvider.createEvent(newEvent);
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (created != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dogadjaj je uspesno objavljen!')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>().categories;
    final geoapifyService = context.read<GeoapifyService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Izmeni dogadjaj' : 'Novi dogadjaj'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CustomTextField(
              controller: _titleController,
              label: 'Naziv dogadjaja *',
              hint: 'npr. Letnji koncert u parku',
              prefixIcon: Icons.title_rounded,
              validator: (v) =>
                  AppValidators.minLength(v, 4, label: 'Naziv dogadjaja'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: categories.any((c) => c.id == _selectedCategoryId)
                  ? _selectedCategoryId
                  : null,
              decoration: const InputDecoration(
                labelText: 'Kategorija *',
                prefixIcon: Icon(Icons.category_outlined, size: 20),
              ),
              items: categories
                  .map(
                    (cat) => DropdownMenuItem<String>(
                      value: cat.id,
                      child: Row(
                        children: [
                          Icon(cat.icon, size: 18, color: cat.color),
                          const SizedBox(width: 8),
                          Text(cat.name),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _selectedCategoryId = value),
              validator: (value) =>
                  value == null ? 'Izaberite kategoriju' : null,
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDateTime,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Datum i vreme odrzavanja *',
                  prefixIcon: Icon(Icons.calendar_month_rounded, size: 20),
                  suffixIcon: Icon(Icons.edit_calendar_rounded, size: 20),
                ),
                child: Text(
                  DateFormatter.formatEventDateTime(_selectedDateTime),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            AddressAutocompleteField(
              controller: _addressController,
              geoapifyService: geoapifyService,
              validator: (v) =>
                  AppValidators.requiredField(v, label: 'Adresa'),
              onSuggestionSelected: (suggestion) {
                setState(() {
                  _cityController.text = suggestion.city;
                  _latitude = suggestion.latitude;
                  _longitude = suggestion.longitude;
                });
              },
            ),
            const SizedBox(height: 6),
            Text(
              'Koordinate za prognozu: ${_latitude.toStringAsFixed(4)}, ${_longitude.toStringAsFixed(4)}',
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _cityController,
              label: 'Grad *',
              prefixIcon: Icons.location_city_rounded,
              validator: (v) => AppValidators.requiredField(v, label: 'Grad'),
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _descriptionController,
              label: 'Opis dogadjaja *',
              hint: 'Detaljnije opisite program, ulaz, satnicu...',
              maxLines: 4,
              validator: (v) =>
                  AppValidators.minLength(v, 10, label: 'Opis dogadjaja'),
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _maxAttendeesController,
              label: 'Maksimalan broj ucesnika (opciono)',
              hint: 'npr. 100',
              prefixIcon: Icons.groups_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: const Text(
                'Dogadjaj na otvorenom',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
              ),
              subtitle: const Text(
                'Prikazuje relevantnu preporuku uz vremensku prognozu.',
                style: TextStyle(fontSize: 12.5),
              ),
              value: _isOutdoor,
              onChanged: (v) => setState(() => _isOutdoor = v),
            ),
            const SizedBox(height: 10),
            CustomTextField(
              controller: _imageUrlController,
              label: 'URL naslovne slike (opciono)',
              hint: 'https://...',
              prefixIcon: Icons.image_outlined,
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(
                  AppConstants.eventCoverPresets.length,
                  (index) {
                    final url = AppConstants.eventCoverPresets[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text('Primer ${index + 1}'),
                        onPressed: () {
                          _imageUrlController.text = url;
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: widget.isEditing ? 'Sacuvaj izmene' : 'Objavi dogadjaj',
              icon: widget.isEditing
                  ? Icons.save_rounded
                  : Icons.publish_rounded,
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
