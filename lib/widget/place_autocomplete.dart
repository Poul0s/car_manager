import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Champ texte qui propose les lieux déjà saisis (les plus récents d'abord) et filtre pendant la frappe.
/// Toute saisie libre reste possible : les suggestions ne sont qu'une aide.
class PlaceAutocomplete extends StatefulWidget {
  const PlaceAutocomplete({
    super.key,
    required this.controller,
    required this.label,
    required this.places,
    this.icon = Icons.place_outlined,
    this.maxLength = 64,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final List<String> places;
  final IconData icon;
  final int maxLength;
  final FormFieldValidator<String>? validator;

  @override
  State<PlaceAutocomplete> createState() => _PlaceAutocompleteState();
}

class _PlaceAutocompleteState extends State<PlaceAutocomplete> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Iterable<String> _options(TextEditingValue value) {
    final query = value.text.trim().toLowerCase();
    return widget.places
        // pas de suggestion qui répète exactement ce qui est déjà tapé
        .where((place) => query.isEmpty || (place.toLowerCase().contains(query) && place.toLowerCase() != query))
        .take(6);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => RawAutocomplete<String>(
        textEditingController: widget.controller,
        focusNode: _focusNode,
        optionsBuilder: _options,
        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) => TextFormField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: widget.label,
            border: const OutlineInputBorder(),
            prefixIcon: Icon(widget.icon),
          ),
          inputFormatters: [LengthLimitingTextInputFormatter(widget.maxLength)],
          textCapitalization: TextCapitalization.sentences,
          validator: widget.validator,
        ),
        optionsViewBuilder: (context, onSelected, options) => Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 240, maxWidth: constraints.maxWidth),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: [
                  for (final option in options)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.history, size: 18),
                      title: Text(option),
                      onTap: () => onSelected(option),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
