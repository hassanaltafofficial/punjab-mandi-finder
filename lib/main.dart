import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models/mandi.dart';
import 'screens/mandi_form_page.dart';
import 'screens/mandi_map_tab.dart';
import 'services/mandi_service.dart';

void main() {
  runApp(const PunjabMandiFinderApp());
}

class PunjabMandiFinderApp extends StatelessWidget {
  const PunjabMandiFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Punjab Mandi Finder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B4D)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F2),
      ),
      home: const MandiHomePage(),
    );
  }
}

class MandiHomePage extends StatefulWidget {
  const MandiHomePage({super.key});

  @override
  State<MandiHomePage> createState() => _MandiHomePageState();
}

class _MandiHomePageState extends State<MandiHomePage> {
  List<Mandi> _mandis = [];
  bool _loading = true;
  String? _error;
  String _query = '';
  String _crop = 'All crops';

  @override
  void initState() {
    super.initState();
    _load();
  }

  // GET: read all mandis from the API
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    if (!MandiService.isConfigured) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'API URL not configured. Tap the settings icon, then enter your /mandis URL.';
      });
      MandiService.lastCall = 'GET not configured';
      return;
    }
    try {
      final data = await MandiService.getAll();
      if (!mounted) return;
      setState(() => _mandis = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // POST (new) or PUT (edit), then GET again
  Future<void> _openForm({Mandi? existing, double? lat, double? lng}) async {
    final result = await Navigator.push<Mandi>(
      context,
      MaterialPageRoute(
        builder: (_) => MandiFormPage(mandi: existing, lat: lat, lng: lng),
      ),
    );
    if (result == null || !mounted) return;
    try {
      if (existing == null) {
        final created = await MandiService.create(result); // POST
        if (!mounted) return;
        _toast('Created "${created.name}" (POST, id ${created.id})');
      } else {
        await MandiService.update(result); // PUT
        if (!mounted) return;
        _toast('Updated "${result.name}" (PUT)');
      }
      await _load();
    } catch (e) {
      if (!mounted) return;
      _toast('$e');
    }
  }

  // DELETE with a confirmation dialog
  Future<void> _delete(Mandi mandi) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete mandi?'),
        content: Text('"${mandi.name}" will be removed from the API.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await MandiService.remove(mandi.id); // DELETE
      if (!mounted) return;
      _toast('Deleted "${mandi.name}" (DELETE)');
      await _load();
    } catch (e) {
      if (!mounted) return;
      _toast('$e');
    }
  }

  // Google Maps directions link opened with url_launcher
  Future<void> _directions(Mandi mandi) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${mandi.lat},${mandi.lng}',
    );
    final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      _toast('Could not open Google Maps directions.');
    }
  }

  Future<void> _configureApi() async {
    final controller = TextEditingController(text: MandiService.apiUrl);
    if (controller.text == 'PASTE_YOUR_MOCKAPI_URL_HERE/mandis') {
      controller.clear();
    }
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Connect MockAPI'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'MockAPI mandis URL',
            hintText: 'https://your-project.mockapi.io/mandis',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Connect'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || !mounted) return;

    final uri = Uri.tryParse(result);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      _toast('Enter a valid HTTP or HTTPS /mandis URL.');
      return;
    }
    MandiService.apiUrl = result;
    await _load();
  }

  void _showDetails(Mandi mandi) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mandi.name,
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text('City: ${mandi.city}'),
            Text('Main crop: ${mandi.mainCrop}'),
            Text('Rate: Rs. ${mandi.ratePerMaund.toStringAsFixed(0)} / maund'),
            Text('Phone: ${mandi.phone}'),
            Text('Status: ${mandi.openNow ? 'Open now' : 'Closed'}'),
            Text(
              'Location: ${mandi.lat.toStringAsFixed(4)}, ${mandi.lng.toStringAsFixed(4)}',
            ),
            Text('API id: ${mandi.id}'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _directions(mandi);
                  },
                  icon: const Icon(Icons.directions),
                  label: const Text('Directions'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _openForm(existing: mandi);
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _delete(mandi);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Mandi> get _filtered {
    final q = _query.trim().toLowerCase();
    return _mandis.where((m) {
      final matchesSearch =
          q.isEmpty ||
          m.name.toLowerCase().contains(q) ||
          m.city.toLowerCase().contains(q) ||
          m.mainCrop.toLowerCase().contains(q);
      final matchesCrop = _crop == 'All crops' || m.mainCrop == _crop;
      return matchesSearch && matchesCrop;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Punjab Mandi Finder',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              tooltip: 'Configure MockAPI',
              onPressed: _configureApi,
              icon: const Icon(Icons.settings_outlined),
            ),
            IconButton(
              tooltip: 'Reload (GET)',
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Mandis', icon: Icon(Icons.list)),
              Tab(text: 'Map', icon: Icon(Icons.map_outlined)),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('Add mandi'),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.grey.shade200,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(
                'Last request: ${MandiService.lastCall}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            Expanded(
              child: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildListTab(),
                  MandiMapTab(
                    mandis: _mandis,
                    onMandiTap: _showDetails,
                    onLongPress: (point) =>
                        _openForm(lat: point.latitude, lng: point.longitude),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListTab() {
    final crops = <String>{'All crops', ..._mandis.map((m) => m.mainCrop)};

    Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 8),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            FilledButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    } else if (_filtered.isEmpty) {
      content = const Center(child: Text('No mandis found.'));
    } else {
      content = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
        itemCount: _filtered.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final m = _filtered[index];
          return Card(
            color: Colors.white,
            elevation: 0,
            child: ListTile(
              onTap: () => _showDetails(m),
              title: Text(
                m.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${m.city} - ${m.mainCrop} - Rs. ${m.ratePerMaund.toStringAsFixed(0)} / maund',
              ),
              trailing: Text(
                m.openNow ? 'Open' : 'Closed',
                style: TextStyle(
                  color: m.openNow ? const Color(0xFF176B4D) : Colors.blueGrey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search by mandi, city or crop',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: crops.map((crop) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(crop),
                  selected: _crop == crop,
                  onSelected: (_) => setState(() => _crop = crop),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(child: content),
      ],
    );
  }
}
