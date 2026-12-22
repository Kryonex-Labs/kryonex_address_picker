import 'package:flutter/material.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';

import 'sample_data.dart';

void main() => runApp(const ExampleApp());

/// Example host application id — used as the OSM tile `userAgentPackageName`
/// (every host MUST set this to its own id, per OSM tile usage policy).
const _osmUserAgent = 'com.kryonex.addresspicker.example';

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Address Picker Example',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: _themeMode,
      home: HomePage(onThemeModeChanged: (m) => setState(() => _themeMode = m)),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.onThemeModeChanged});

  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<HomePage> createState() => _HomePageState();
}

/// How the picker resolves its theme in this demo.
enum _ThemeSource {
  /// Bridge the host's Material theme (default) — picker matches the app.
  hostMaterial,

  /// Pass an explicit custom ForUI theme (deep-purple).
  customForUi,

  /// Pass neither — the picker falls back to the ForUI neutral theme.
  forUiDefault,
}

class _HomePageState extends State<HomePage> {
  /// Host-owned saved addresses. Mutated when the user deletes one from the
  /// picker (see [_onDeleteAddress]).
  late List<SavedAddress> _saved = sampleSavedAddresses();

  SelectedAddress? _result;

  /// Which theme the picker uses. Defaults to bridging the host Material theme.
  _ThemeSource _themeSource = _ThemeSource.hostMaterial;

  /// Toggle: pass a translated/custom [AddressPickerStrings].
  bool _useCustomStrings = false;

  /// Visual style of the app-bar back button.
  PickerBackButtonStyle _backButtonStyle = PickerBackButtonStyle.plain;

  /// Toggles for the optional details-screen sections.
  bool _showAddressLabel = true;
  bool _showReceiverDetails = true;

  // ─── Theming ────────────────────────────────────────────────────────────────

  /// A deliberately loud custom ForUI theme so the override is obvious.
  FThemeData _customTheme() {
    final base = FTheme.neutral.light.touch;
    return FThemeData(
      colors: base.colors.copyWith(
        primary: Colors.deepPurple,
        primaryForeground: Colors.white,
      ),
      touch: true,
    );
  }

  /// A custom copy deck (here just reworded English; swap for a translated
  /// [AddressPickerStrings] in a real app — see README "Localization").
  static const _customStrings = AddressPickerStrings(
    homeTitle: 'Where should we deliver?',
    searchHint: 'Search street, area, landmark…',
    confirmLocation: 'Drop pin here',
    saveAddress: 'Save this address',
    requestFromFriend: 'Ask a friend for their address',
  );

  AddressPickerConfig _config() => AddressPickerConfig(
    theme: _themeSource == _ThemeSource.customForUi ? _customTheme() : null,
    // Bridge the host Material theme by default so the picker matches the app.
    materialTheme: _themeSource == _ThemeSource.hostMaterial
        ? Theme.of(context)
        : null,
    strings: _useCustomStrings ? _customStrings : const AddressPickerStrings(),
    backButtonStyle: _backButtonStyle,
    showAddressLabel: _showAddressLabel,
    showReceiverDetails: _showReceiverDetails,
    osmUserAgentPackageName: _osmUserAgent,
    countryCodes: const ['in'],
    savedAddresses: _saved,
    onShareAddress: _onShareAddress,
    onEditAddress: _onEditAddress,
    onDeleteAddress: _onDeleteAddress,
    onRequestFromFriend: _onRequestFromFriend,
    onPickContact: _onPickContact,
    detailFields: const [
      AddressFieldSpec.houseAndFloor,
      AddressFieldSpec.buildingAndBlock,
      AddressFieldSpec.landmarkAndArea,
      AddressFieldSpec.deliveryNotes,
    ],
  );

  // ─── Callbacks (host-owned) ───────────────────────────────────────────────

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onShareAddress(SavedAddress a) =>
      _snack('Share "${a.label}" (host-owned)');

  void _onEditAddress(SavedAddress a) =>
      _snack('Edit "${a.label}" (host-owned)');

  void _onRequestFromFriend() =>
      _snack('Open WhatsApp to request an address (host-owned)');

  /// Returns a fake contact. A real host would open the OS contact picker.
  Future<({String name, String phone})?> _onPickContact() async =>
      (name: 'Riya Kapoor', phone: '9123456789');

  /// Confirms, then removes from the host's own list and returns `true` so the
  /// picker drops the row.
  Future<bool> _onDeleteAddress(SavedAddress a) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete address?'),
        content: Text('Remove "${a.label}" from your saved addresses?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => _saved = _saved.where((s) => s.id != a.id).toList());
      return true;
    }
    return false;
  }

  // ─── Launchers ────────────────────────────────────────────────────────────

  Future<void> _openPicker() async {
    final result = await showAddressPicker(context, config: _config());
    if (result != null) setState(() => _result = result);
  }

  /// Opens directly on the map-pin screen at a coordinate (edit-address flow).
  Future<void> _openAtLocation() async {
    final result = await showAddressPicker(
      context,
      config: _config(),
      initialLatLng: const LatLng(19.0896, 72.8262),
    );
    if (result != null) setState(() => _result = result);
  }

  // ─── UI ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Address Picker Example'),
        actions: [
          PopupMenuButton<ThemeMode>(
            icon: const Icon(Icons.brightness_6),
            tooltip: 'App theme mode',
            onSelected: widget.onThemeModeChanged,
            itemBuilder: (_) => const [
              PopupMenuItem(value: ThemeMode.system, child: Text('System')),
              PopupMenuItem(value: ThemeMode.light, child: Text('Light')),
              PopupMenuItem(value: ThemeMode.dark, child: Text('Dark')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 16, bottom: 4),
              child: Text('Picker theme source'),
            ),
            RadioGroup<_ThemeSource>(
              groupValue: _themeSource,
              onChanged: (v) => setState(() => _themeSource = v!),
              child: const Column(
                children: [
                  RadioListTile<_ThemeSource>(
                    title: Text('Host Material theme (bridged)'),
                    subtitle: Text('Pass materialTheme: Theme.of(context)'),
                    value: _ThemeSource.hostMaterial,
                  ),
                  RadioListTile<_ThemeSource>(
                    title: Text('Custom ForUI theme'),
                    subtitle: Text('Pass config.theme (deep-purple)'),
                    value: _ThemeSource.customForUi,
                  ),
                  RadioListTile<_ThemeSource>(
                    title: Text('ForUI default (no host theme)'),
                    subtitle: Text('Pass neither — ForUI neutral fallback'),
                    value: _ThemeSource.forUiDefault,
                  ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Custom strings'),
              subtitle: const Text('Pass a reworded AddressPickerStrings'),
              value: _useCustomStrings,
              onChanged: (v) => setState(() => _useCustomStrings = v),
            ),
            SwitchListTile(
              title: const Text('Address label'),
              subtitle: const Text('showAddressLabel: Home / Work / Other'),
              value: _showAddressLabel,
              onChanged: (v) => setState(() => _showAddressLabel = v),
            ),
            SwitchListTile(
              title: const Text('Receiver details'),
              subtitle: const Text('showReceiverDetails: name + phone'),
              value: _showReceiverDetails,
              onChanged: (v) => setState(() => _showReceiverDetails = v),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.only(left: 16, bottom: 4),
              child: Text('Back button style'),
            ),
            RadioGroup<PickerBackButtonStyle>(
              groupValue: _backButtonStyle,
              onChanged: (v) => setState(() => _backButtonStyle = v!),
              child: const Column(
                children: [
                  RadioListTile<PickerBackButtonStyle>(
                    title: Text('Plain'),
                    subtitle: Text('Bare icon, no border/fill'),
                    value: PickerBackButtonStyle.plain,
                  ),
                  RadioListTile<PickerBackButtonStyle>(
                    title: Text('Outlined'),
                    subtitle: Text('40dp circle with border'),
                    value: PickerBackButtonStyle.outlined,
                  ),
                  RadioListTile<PickerBackButtonStyle>(
                    title: Text('Filled'),
                    subtitle: Text('40dp soft-filled circle'),
                    value: PickerBackButtonStyle.filled,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_saved.length} saved address(es) — delete one in the picker '
              'to see the host list shrink.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _openPicker,
              icon: const Icon(Icons.location_on),
              label: const Text('Pick an Address'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _openAtLocation,
              icon: const Icon(Icons.edit_location_alt_outlined),
              label: const Text('Open at a location (map-pin root)'),
            ),
            const SizedBox(height: 24),
            if (_result != null) _ResultCard(result: _result!),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final SelectedAddress result;

  @override
  Widget build(BuildContext context) {
    final a = result.address;
    final r = result.receiver;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selected Address',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _kv(
              'From saved?',
              result.isSaved ? 'yes (${result.savedAddressId})' : 'no',
            ),
            _kv('Label', result.label),
            _kv('Label type', result.labelType?.name),
            _kv('Display', a.displayName),
            _kv('City', a.city),
            _kv('Lat/Lng', '${a.latLng.latitude}, ${a.latLng.longitude}'),
            if (result.details != null) ...[
              const Divider(),
              for (final e in result.details!.values.entries)
                _kv(e.key, e.value),
            ],
            if (r != null) ...[
              const Divider(),
              _kv('Receiver', r.name),
              _kv('Phone', '${r.dialCode} ${r.phone}'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _kv(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
