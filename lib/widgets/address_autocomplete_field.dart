import 'dart:async';

import 'package:flutter/material.dart';
import 'package:prvaapk/consts/app_colors.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/models/address_suggestion_model.dart';
import 'package:prvaapk/services/geoapify_service.dart';

/// Polje sa automatskim predlaganjem adresa (Geoapify Autocomplete API).
class AddressAutocompleteField extends StatefulWidget {
  const AddressAutocompleteField({
    super.key,
    required this.controller,
    required this.geoapifyService,
    required this.onSuggestionSelected,
    this.validator,
  });

  final TextEditingController controller;
  final GeoapifyService geoapifyService;
  final ValueChanged<AddressSuggestion> onSuggestionSelected;
  final String? Function(String?)? validator;

  @override
  State<AddressAutocompleteField> createState() =>
      _AddressAutocompleteFieldState();
}

class _AddressAutocompleteFieldState extends State<AddressAutocompleteField> {
  Timer? _debounce;
  List<AddressSuggestion> _suggestions = [];
  bool _isSearching = false;
  bool _showSuggestions = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onTextChanged(String query) {
    _debounce?.cancel();
    if (query.trim().length < 3) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    _debounce = Timer(AppConstants.searchDebounce, () async {
      if (!mounted) return;
      setState(() => _isSearching = true);
      final results = await widget.geoapifyService.searchAddresses(query);
      if (!mounted) return;
      setState(() {
        _suggestions = results;
        _isSearching = false;
        _showSuggestions = results.isNotEmpty;
      });
    });
  }

  void _selectSuggestion(AddressSuggestion item) {
    widget.controller.text = item.street;
    widget.onSuggestionSelected(item);
    setState(() {
      _showSuggestions = false;
      _suggestions = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          onChanged: _onTextChanged,
          decoration: InputDecoration(
            labelText: 'Adresa odrzavanja *',
            hintText: 'Pocnite da kucate ulicu ili trg (npr. Trg slobode)',
            prefixIcon: const Icon(Icons.location_searching_rounded, size: 20),
            suffixIcon: _isSearching
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
        ),
        if (_showSuggestions)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _suggestions.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final item = _suggestions[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.place_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  title: Text(
                    item.formattedAddress,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    '${item.city} (${item.latitude.toStringAsFixed(4)}, ${item.longitude.toStringAsFixed(4)})',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  onTap: () => _selectSuggestion(item),
                );
              },
            ),
          ),
      ],
    );
  }
}
