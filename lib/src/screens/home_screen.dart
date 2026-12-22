import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:latlong2/latlong.dart';

import '../hooks/use_address_search.dart';
import '../hooks/use_current_location.dart';
import '../models/place_prediction.dart';
import '../models/saved_address.dart';
import '../models/structured_address.dart';
import '../theme/material_bridge.dart';
import '../theme/picker_material_theme.dart';
import '../theme/picker_theme.dart';
import '../widgets/home_body.dart';
import '../widgets/picker_app_bar.dart';
import '../widgets/search_field.dart';
import '../widgets/search_results.dart';

/// The picker's home screen: search field, quick actions (current location /
/// add new / request from friend) and the host-owned saved-addresses list.
class HomeScreen extends HookWidget {
  const HomeScreen({
    super.key,
    required this.config,
    required this.onSearchResultSelected,
    required this.onUseCurrentLocation,
    required this.onAddNewAddress,
    required this.onSavedSelected,
  });

  /// Picker configuration.
  final AddressPickerConfig config;

  /// Called when a search result is selected (→ map pin centered on it).
  final ValueChanged<StructuredAddress> onSearchResultSelected;

  /// Called with the resolved coordinates when "use my current location" picks.
  final ValueChanged<LatLng> onUseCurrentLocation;

  /// Called when "add new address" is tapped.
  final VoidCallback onAddNewAddress;

  /// Called when an existing saved address is tapped (returns immediately).
  final ValueChanged<SavedAddress> onSavedSelected;

  @override
  Widget build(BuildContext context) {
    final strings = config.strings;
    final queryController = useTextEditingController();
    final query = useState('');

    final effectiveLang = useMemoized(() {
      if (config.searchLanguage != null) return config.searchLanguage;
      if (!config.localeAwareSearch) return null;
      return Localizations.maybeLocaleOf(context)?.languageCode ??
          PlatformDispatcher.instance.locale.languageCode;
    }, [config.searchLanguage, config.localeAwareSearch]);

    final geocodingService = useMemoized(
      () => config.createGeocodingService(),
      [config],
    );
    useEffect(() {
      if (config.geocodingService != null) return null;
      return geocodingService.dispose;
    }, [geocodingService]);

    final searchState = useAddressSearch(
      query.value,
      service: geocodingService,
      countryCodes: config.countryCodes,
      lang: effectiveLang,
    );
    final resolvingIndex = useState<int?>(null);
    final knownLocation = useKnownLocation();
    final locationState = useCurrentLocation();

    // Render the host's live list minus the rows the user confirmed deleting,
    // so host updates to `config.savedAddresses` still flow through.
    final deletedIds = useState<Set<String>>(const {});
    final visibleSaved = config.savedAddresses
        .where((a) => !deletedIds.value.contains(a.id))
        .toList();

    useEffect(() {
      void listener() => query.value = queryController.text;
      queryController.addListener(listener);
      return () => queryController.removeListener(listener);
    }, [queryController]);

    Future<void> onPredictionTap(int index, PlacePrediction prediction) async {
      if (resolvingIndex.value != null) return;
      resolvingIndex.value = index;
      try {
        final result = await geocodingService.placeDetails(prediction.placeId);
        if (!context.mounted) return;
        if (result == null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(strings.resolveAddressError)));
        } else {
          onSearchResultSelected(result.toStructuredAddress());
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[AddressPicker] onPredictionTap error: ${e.runtimeType}');
        }
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(strings.resolveAddressError)));
        }
      } finally {
        if (context.mounted) resolvingIndex.value = null;
      }
    }

    Future<void> handleCurrentLocation() async {
      if (locationState.isLoading) return;
      final result = await locationState.fetch();
      if (!context.mounted) return;
      if (result.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result.error!.message(strings))));
      } else if (result.location != null) {
        onUseCurrentLocation(result.location!);
      }
    }

    final theme = resolveTheme(
      context,
      forUiTheme: config.theme,
      materialTheme: config.materialTheme,
    );
    final colors = theme.colors;
    final textDirection = Directionality.of(context);

    return PickerThemeScope(
      theme: theme,
      hostMaterialTheme: config.theme == null ? config.materialTheme : null,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: PickerAppBar(
          title: strings.homeTitle,
          theme: theme,
          colors: colors,
          backSemanticLabel: strings.back,
          onBack: () => Navigator.of(context).pop(),
          backButtonStyle: config.backButtonStyle,
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: SearchField(
                  controller: queryController,
                  hint: strings.searchHint,
                  colors: colors,
                  theme: theme,
                  clearSemanticLabel: strings.clearSearch,
                ),
              ),
              Expanded(
                child: query.value.isNotEmpty
                    ? SearchResultsView(
                        state: searchState,
                        resolvingIndex: resolvingIndex.value,
                        onPredictionTap: onPredictionTap,
                        onResultTap: onSearchResultSelected,
                        theme: theme,
                        colors: colors,
                        strings: strings,
                      )
                    : HomeBody(
                        config: config,
                        strings: strings,
                        theme: theme,
                        colors: colors,
                        textDirection: textDirection,
                        saved: visibleSaved,
                        knownLocation: knownLocation,
                        locationLoading: locationState.isLoading,
                        onCurrentLocationTap: handleCurrentLocation,
                        onAddNewAddress: onAddNewAddress,
                        onSavedSelected: onSavedSelected,
                        onDeleted: (id) {
                          if (!context.mounted) return;
                          deletedIds.value = {...deletedIds.value, id};
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
