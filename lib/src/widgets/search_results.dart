import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../hooks/use_address_search.dart';
import '../models/address_picker_strings.dart';
import '../models/place_prediction.dart';
import '../models/structured_address.dart';
import 'address_tile.dart';
import 'prediction_tile.dart';

/// Inline search results (autocomplete predictions or structured results).
class SearchResultsView extends StatelessWidget {
  const SearchResultsView({
    super.key,
    required this.state,
    required this.resolvingIndex,
    required this.onPredictionTap,
    required this.onResultTap,
    required this.theme,
    required this.colors,
    required this.strings,
  });

  final AddressSearchState state;
  final int? resolvingIndex;
  final Future<void> Function(int, PlacePrediction) onPredictionTap;
  final ValueChanged<StructuredAddress> onResultTap;
  final FThemeData theme;
  final FColors colors;
  final AddressPickerStrings strings;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: CircularProgressIndicator(color: colors.primary),
        ),
      );
    }

    if (state.error != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: FAlert(title: Text(strings.searchError)),
      );
    }

    if (state.predictions.isNotEmpty) {
      return ListView.builder(
        itemCount: state.predictions.length,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        itemBuilder: (context, index) {
          final prediction = state.predictions[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PredictionTile(
              prediction: prediction,
              isLoading: resolvingIndex == index,
              onTap: () => onPredictionTap(index, prediction),
            ),
          );
        },
      );
    }

    if (state.results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            strings.noResults,
            style: theme.typography.body.sm.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: state.results.length,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      itemBuilder: (context, index) {
        final address = state.results[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AddressTile(
            address: address,
            onTap: () => onResultTap(address),
          ),
        );
      },
    );
  }
}
