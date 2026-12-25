import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'studio_modules.dart';

const ink = Color(0xFF2D2926);
const mutedInk = Color(0xFF817972);
const paper = Color(0xFFFAF8F5);
const wine = Color(0xFF7F3345);
const gold = Color(0xFFB88A4A);

void main() => runApp(const AttirraApp());

class AttirraApp extends StatefulWidget {
  const AttirraApp({super.key});

  @override
  State<AttirraApp> createState() => _AttirraAppState();
}

class _AttirraAppState extends State<AttirraApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  int _tab = 0;
  String? _infoPage;
  late SharedPreferences _prefs;
  bool _ready = false;
  final Set<String> _favorites = {};
  final List<Map<String, String>> _designs = [];
  final Set<int> _savedPalettes = {};
  final Map<String, Map<String, String>> _eventPlans = {};
  final List<bool> _checked = List.filled(checklistItems.length, false);
  Map<String, String> _styleProfile = Map.of(styleDnaDefaults);
  String _search = '';
  String _category = 'All looks';
  String _occasion = 'All occasions';
  String _colour = 'Any colour';
  int _paletteIndex = 0;
  String _profileName = '';
  String _profileEmail = '';

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    _prefs = await SharedPreferences.getInstance();
    _favorites.addAll(_prefs.getStringList('attirra.favorites') ?? []);
    _savedPalettes.addAll(
      (_prefs.getStringList('attirra.palettes') ?? [])
          .map(int.tryParse)
          .whereType<int>()
          .where((index) => index >= 0 && index < palettes.length),
    );
    final eventPlans = _prefs.getString('attirra.event-plans');
    if (eventPlans != null) {
      final decoded = jsonDecode(eventPlans);
      if (decoded is Map<String, dynamic>) {
        for (final entry in decoded.entries) {
          if (entry.value is Map<String, dynamic>) {
            _eventPlans[entry.key] = (entry.value as Map<String, dynamic>).map(
              (key, value) => MapEntry(key, '$value'),
            );
          }
        }
      }
    }
    final styleProfile = _prefs.getString('attirra.style-dna');
    if (styleProfile != null) {
      final decoded = jsonDecode(styleProfile);
      if (decoded is Map<String, dynamic>) {
        _styleProfile = {
          ...styleDnaDefaults,
          ...decoded.map((key, value) => MapEntry(key, '$value')),
        };
      }
    }
    final designs = _prefs.getStringList('attirra.designs') ?? [];
    for (final design in designs) {
      final decoded = jsonDecode(design);
      if (decoded is Map<String, dynamic>) {
        _designs.add(decoded.map((key, value) => MapEntry(key, '$value')));
      }
    }
    final checked = _prefs.getStringList('attirra.checklist') ?? [];
    for (
      var index = 0;
      index < checked.length && index < _checked.length;
      index++
    ) {
      _checked[index] = checked[index] == 'true';
    }
    _profileName = _prefs.getString('attirra.name') ?? '';
    _profileEmail = _prefs.getString('attirra.email') ?? '';
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _toggleFavorite(Outfit outfit) async {
    setState(() {
      if (!_favorites.add(outfit.id)) _favorites.remove(outfit.id);
    });
    await _prefs.setStringList('attirra.favorites', _favorites.toList());
  }

  Future<void> _saveDesign(Map<String, String> design) async {
    final savedDesign = Map<String, String>.of(design)
      ..putIfAbsent(
        'id',
        () => DateTime.now().microsecondsSinceEpoch.toString(),
      );
    setState(() => _designs.insert(0, savedDesign));
    await _prefs.setStringList(
      'attirra.designs',
      _designs.map(jsonEncode).toList(),
    );
    if (mounted) {
      _showMessage('Your design is saved to Saved looks.');
    }
  }

  Future<void> _deleteDesign(Map<String, String> design) async {
    setState(() {
      _designs.removeWhere(
        (saved) =>
            identical(saved, design) ||
            (design['id'] != null && saved['id'] == design['id']),
      );
    });
    await _prefs.setStringList(
      'attirra.designs',
      _designs.map(jsonEncode).toList(),
    );
    if (mounted) {
      _messengerKey.currentState?.showSnackBar(
        AttirraNotice.snackBar(
          AttirraNoticeType.information,
          'The saved design was removed from your local vault.',
        ),
      );
    }
  }

  Future<void> _toggleChecklist(int index, bool value) async {
    setState(() => _checked[index] = value);
    await _prefs.setStringList(
      'attirra.checklist',
      _checked.map((item) => '$item').toList(),
    );
  }

  Future<void> _saveProfile(String name, String email) async {
    setState(() {
      _profileName = name;
      _profileEmail = email;
    });
    await _prefs.setString('attirra.name', name);
    await _prefs.setString('attirra.email', email);
  }

  Future<void> _saveStyleProfile(Map<String, String> profile) async {
    setState(() => _styleProfile = Map.of(profile));
    await _prefs.setString('attirra.style-dna', jsonEncode(profile));
    if (mounted) {
      _showMessage('Your Style DNA is saved on this device.');
    }
  }

  void _showMessage(String message) {
    final messenger = _messengerKey.currentState;
    if (messenger == null) {
      throw StateError('The Attirra notification host is not available.');
    }
    messenger.showSnackBar(
      AttirraNotice.snackBar(AttirraNoticeType.success, message),
    );
  }

  Future<void> _toggleSavedPalette(int index) async {
    setState(() {
      if (!_savedPalettes.add(index)) _savedPalettes.remove(index);
    });
    await _prefs.setStringList(
      'attirra.palettes',
      _savedPalettes.map((item) => '$item').toList(),
    );
  }

  Future<void> _saveEventPlan(
    String occasion,
    Map<String, String> assignment,
  ) async {
    setState(() => _eventPlans[occasion] = Map.of(assignment));
    await _prefs.setString('attirra.event-plans', jsonEncode(_eventPlans));
    if (mounted) {
      _messengerKey.currentState?.showSnackBar(
        AttirraNotice.snackBar(
          AttirraNoticeType.success,
          '$occasion plan saved to this device.',
        ),
      );
    }
  }

  Future<void> _copyLookSummary(String summary) async {
    await Clipboard.setData(ClipboardData(text: summary));
    if (mounted) {
      _messengerKey.currentState?.showSnackBar(
        AttirraNotice.snackBar(
          AttirraNoticeType.success,
          'Look summary copied. PDF and device share export are not configured.',
        ),
      );
    }
  }

  void _goTo(int tab) {
    setState(() {
      _tab = tab;
      _infoPage = null;
    });
  }

  void _openInfo(String page) {
    setState(() {
      _tab = 5;
      _infoPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: _messengerKey,
      title: 'Attirra — Wedding, beautifully worn',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: wine,
          surface: paper,
          primary: wine,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: ink, height: 1.5),
          bodyMedium: TextStyle(color: ink, height: 1.45),
          titleLarge: TextStyle(color: ink, fontWeight: FontWeight.w600),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE9E2DA)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE9E2DA)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: wine, width: 1.4),
          ),
        ),
      ),
      home: !_ready
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _AppShell(
              tab: _tab,
              infoPage: _infoPage,
              favoriteIds: _favorites,
              designs: _designs,
              savedPalettes: _savedPalettes,
              styleProfile: _styleProfile,
              checkedItems: _checked,
              eventPlans: _eventPlans,
              profileName: _profileName,
              profileEmail: _profileEmail,
              search: _search,
              category: _category,
              occasion: _occasion,
              colour: _colour,
              paletteIndex: _paletteIndex,
              onTab: _goTo,
              onInfo: _openInfo,
              onSearch: (value) => setState(() => _search = value),
              onCategory: (value) => setState(() => _category = value),
              onOccasion: (value) => setState(() => _occasion = value),
              onColour: (value) => setState(() => _colour = value),
              onPalette: () => setState(() => _paletteIndex++),
              onFavorite: _toggleFavorite,
              onSaveDesign: _saveDesign,
              onDeleteDesign: _deleteDesign,
              onCopySummary: _copyLookSummary,
              onTogglePalette: _toggleSavedPalette,
              onSaveStyleProfile: _saveStyleProfile,
              onChecklist: _toggleChecklist,
              onSaveEventPlan: _saveEventPlan,
              onSaveProfile: _saveProfile,
            ),
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell({
    required this.tab,
    required this.infoPage,
    required this.favoriteIds,
    required this.designs,
    required this.savedPalettes,
    required this.styleProfile,
    required this.checkedItems,
    required this.eventPlans,
    required this.profileName,
    required this.profileEmail,
    required this.search,
    required this.category,
    required this.occasion,
    required this.colour,
    required this.paletteIndex,
    required this.onTab,
    required this.onInfo,
    required this.onSearch,
    required this.onCategory,
    required this.onOccasion,
    required this.onColour,
    required this.onPalette,
    required this.onFavorite,
    required this.onSaveDesign,
    required this.onDeleteDesign,
    required this.onCopySummary,
    required this.onTogglePalette,
    required this.onSaveStyleProfile,
    required this.onChecklist,
    required this.onSaveEventPlan,
    required this.onSaveProfile,
  });

  final int tab;
  final String? infoPage;
  final Set<String> favoriteIds;
  final List<Map<String, String>> designs;
  final Set<int> savedPalettes;
  final Map<String, String> styleProfile;
  final List<bool> checkedItems;
  final Map<String, Map<String, String>> eventPlans;
  final String profileName;
  final String profileEmail;
  final String search;
  final String category;
  final String occasion;
  final String colour;
  final int paletteIndex;
  final ValueChanged<int> onTab;
  final ValueChanged<String> onInfo;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onCategory;
  final ValueChanged<String> onOccasion;
  final ValueChanged<String> onColour;
  final VoidCallback onPalette;
  final ValueChanged<Outfit> onFavorite;
  final ValueChanged<Map<String, String>> onSaveDesign;
  final ValueChanged<Map<String, String>> onDeleteDesign;
  final ValueChanged<String> onCopySummary;
  final ValueChanged<int> onTogglePalette;
  final ValueChanged<Map<String, String>> onSaveStyleProfile;
  final void Function(int, bool) onChecklist;
  final void Function(String, Map<String, String>) onSaveEventPlan;
  final void Function(String, String) onSaveProfile;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 980;
    final page = _buildPage();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              tab: tab,
              profileName: profileName,
              isWide: isWide,
              onTab: onTab,
              onProfile: () => onTab(5),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1440),
                  child: page,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: tab > 4 ? 4 : tab,
              onDestinationSelected: onTab,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xFFF2E5E5),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.checkroom_outlined),
                  selectedIcon: Icon(Icons.checkroom),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.event_note_outlined),
                  selectedIcon: Icon(Icons.event_note),
                  label: 'Planner',
                ),
                NavigationDestination(
                  icon: Icon(Icons.color_lens_outlined),
                  selectedIcon: Icon(Icons.color_lens),
                  label: 'Palette',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Saved',
                ),
              ],
            ),
    );
  }

  Widget _buildPage() {
    switch (tab) {
      case 0:
        return _HomePage(
          onTab: onTab,
          onInfo: onInfo,
          onFavorite: onFavorite,
          favorites: favoriteIds,
          onCustomize: onSaveDesign,
          onCollection: (collection) {
            onCategory(collection);
            onTab(1);
          },
        );
      case 1:
        return _ExplorePage(
          search: search,
          category: category,
          occasion: occasion,
          colour: colour,
          onSearch: onSearch,
          onCategory: onCategory,
          onOccasion: onOccasion,
          onColour: onColour,
          favorites: favoriteIds,
          onFavorite: onFavorite,
          onCustomize: onSaveDesign,
        );
      case 2:
        return _PlannerPage(
          checkedItems: checkedItems,
          eventPlans: eventPlans,
          onChecklist: onChecklist,
          onTab: onTab,
          onSaveEventPlan: onSaveEventPlan,
        );
      case 3:
        return _PalettePage(
          index: paletteIndex,
          savedPaletteIds: savedPalettes,
          onGenerate: onPalette,
          onToggleSaved: onTogglePalette,
        );
      case 4:
        return _SavedPage(
          favorites: favoriteIds,
          designs: designs,
          onFavorite: onFavorite,
          onCustomize: onSaveDesign,
          onDeleteDesign: onDeleteDesign,
        );
      default:
        if (infoPage == 'Gallery') return _GalleryPage(onInfo: onInfo);
        if (infoPage == 'Our story') return _StoryPage(onInfo: onInfo);
        if (infoPage == 'Contact') return _ContactPage();
        if (infoPage == 'Style DNA') {
          return _StyleDnaPage(
            profile: styleProfile,
            onSave: onSaveStyleProfile,
            onOpenComposer: () => onInfo('Look composer'),
          );
        }
        if (infoPage == 'Cultural studio') return const _CulturalStudioPage();
        if (infoPage == 'Look composer') {
          return _LookComposerPage(
            styleProfile: styleProfile,
            onSaveDesign: onSaveDesign,
            onCopySummary: onCopySummary,
          );
        }
        if (infoPage == 'Studio collection') {
          return StudioHubPage(
            savedCount: designs.length,
            onOpen: (module) {
              if (module.destination == 'Planner') {
                onTab(2);
              } else if (module.destination != null) {
                onInfo(module.destination!);
              } else {
                onInfo('Studio:${module.title}');
              }
            },
          );
        }
        if (infoPage != null && infoPage!.startsWith('Studio:')) {
          final title = infoPage!.substring('Studio:'.length);
          final module = studioModules.firstWhere(
            (item) => item.title == title,
          );
          return StudioDetailPage(
            module: module,
            lookNames: outfits.map((outfit) => outfit.name).toList(),
            paletteNames: palettes.map((palette) => palette.name).toList(),
            onSave: onSaveDesign,
            onOpenExisting: onInfo,
          );
        }
        return _MorePage(
          name: profileName,
          email: profileEmail,
          onInfo: onInfo,
          onTab: onTab,
          onSaveProfile: onSaveProfile,
          styleProfile: styleProfile,
        );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.tab,
    required this.profileName,
    required this.isWide,
    required this.onTab,
    required this.onProfile,
  });

  final int tab;
  final String profileName;
  final bool isWide;
  final ValueChanged<int> onTab;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: EdgeInsets.symmetric(horizontal: isWide ? 52 : 20),
      decoration: const BoxDecoration(
        color: paper,
        border: Border(bottom: BorderSide(color: Color(0xFFEDE7E0))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onTab(0),
            child: const Row(
              children: [
                Icon(Icons.local_florist, color: wine, size: 23),
                SizedBox(width: 8),
                Text(
                  'ATTIRRA',
                  style: TextStyle(
                    fontSize: 20,
                    letterSpacing: 3.2,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          if (isWide) ...[
            _NavLink(label: 'Home', index: 0, selected: tab == 0, onTap: onTab),
            _NavLink(
              label: 'Explore',
              index: 1,
              selected: tab == 1,
              onTap: onTab,
            ),
            _NavLink(
              label: 'Occasion planner',
              index: 2,
              selected: tab == 2,
              onTap: onTab,
            ),
            _NavLink(
              label: 'Colour studio',
              index: 3,
              selected: tab == 3,
              onTap: onTab,
            ),
            _NavLink(
              label: 'Saved',
              index: 4,
              selected: tab == 4,
              onTap: onTab,
            ),
            const SizedBox(width: 22),
          ],
          IconButton(
            tooltip: 'Profile and more',
            onPressed: onProfile,
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF1EAE2),
            ),
            icon: const Icon(Icons.person_outline, color: wine),
          ),
          if (isWide) ...[
            const SizedBox(width: 10),
            TextButton(
              onPressed: onProfile,
              child: Text(
                profileName.isEmpty ? 'Sign in' : profileName.split(' ').first,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.index,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final int index;
  final bool selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => onTap(index),
      style: TextButton.styleFrom(
        foregroundColor: selected ? wine : mutedInk,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({
    required this.onTab,
    required this.onInfo,
    required this.onFavorite,
    required this.favorites,
    required this.onCustomize,
    required this.onCollection,
  });
  final ValueChanged<int> onTab;
  final ValueChanged<String> onInfo;
  final ValueChanged<Outfit> onFavorite;
  final Set<String> favorites;
  final ValueChanged<Map<String, String>> onCustomize;
  final ValueChanged<String> onCollection;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    return ListView(
      padding: EdgeInsets.fromLTRB(wide ? 52 : 20, 28, wide ? 52 : 20, 42),
      children: [
        _HeroBanner(
          onExplore: () => onTab(1),
          onStory: () => onInfo('Our story'),
        ),
        const SizedBox(height: 52),
        _SectionHeading(
          eyebrow: 'MADE FOR YOUR MOMENTS',
          title: 'Every celebration, considered.',
          subtitle: 'A little inspiration for every beautiful chapter of the wedding.',
          trailing: TextButton(
            onPressed: () => onTab(1),
            child: const Text('Explore all looks  →'),
          ),
        ),
        const SizedBox(height: 22),
        _OccasionStrip(onTap: () => onTab(2)),
        const SizedBox(height: 52),
        _SectionHeading(
          eyebrow: 'THE EDIT',
          title: 'Looks to fall in love with',
          subtitle: 'Traditional craft, modern silhouettes and all the details in between.',
          trailing: TextButton(
            onPressed: () => onTab(1),
            child: const Text('View collection  →'),
          ),
        ),
        const SizedBox(height: 22),
        _OutfitGrid(
          outfits: outfits.take(4).toList(),
          favorites: favorites,
          onFavorite: onFavorite,
          onCustomize: onCustomize,
        ),
        const SizedBox(height: 56),
        _CollectionBanners(onCollection: onCollection),
        const SizedBox(height: 54),
        _InspirationCard(onInfo: onInfo),
        const SizedBox(height: 38),
        _Footer(onInfo: onInfo),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.onExplore, required this.onStory});
  final VoidCallback onExplore;
  final VoidCallback onStory;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width > 760;
    return Container(
      height: wide
          ? 520
          : width < 450
          ? 660
          : 600,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFFDED2C4),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const _CoverImage(
            url: 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=1800&q=85',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withValues(alpha: .66),
                  Colors.black.withValues(alpha: .30),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 62 : 28,
              vertical: wide ? 38 : 32,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: wide ? 500 : 400,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: wide
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    const Text(
                      'A WEDDING, YOUR WAY',
                      style: TextStyle(
                        color: Color(0xFFF4D9AE),
                        letterSpacing: 2.8,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Wear the feeling\nof the moment.',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: wide ? 50 : 36,
                        height: 1.11,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Discover Indian wedding style, made personal — from the first invite to the last dance.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.65,
                      ),
                    ),
                    const SizedBox(height: 26),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: onExplore,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFF4E8D9),
                            foregroundColor: wine,
                          ),
                          icon: const Icon(Icons.arrow_forward, size: 18),
                          label: const Text('Find your look'),
                        ),
                        OutlinedButton(
                          onPressed: onStory,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                          ),
                          child: const Text('Our story'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 24,
            child: Row(
              children: const [
                Icon(Icons.auto_awesome, color: Colors.white70, size: 15),
                SizedBox(width: 6),
                Text(
                  'CURATED FOR YOUR CELEBRATION',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 9,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.trailing,
  });
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 600;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: const TextStyle(
                  color: gold,
                  letterSpacing: 2.1,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: wide ? 31 : 25,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                subtitle,
                style: const TextStyle(color: mutedInk, fontSize: 13),
              ),
            ],
          ),
        ),
        if (wide && trailing != null) trailing!,
      ],
    );
  }
}

class _OccasionStrip extends StatelessWidget {
  const _OccasionStrip({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: occasionCards.length,
        separatorBuilder: (_, _) => const SizedBox(width: 13),
        itemBuilder: (context, index) {
          final item = occasionCards[index];
          return InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 176,
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: item.$2,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(item.$3, color: item.$4, size: 21),
                  Text(
                    item.$1,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CollectionBanners extends StatelessWidget {
  const _CollectionBanners({required this.onCollection});
  final ValueChanged<String> onCollection;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cardWidth = width > 850 ? (width - 20) / 2 : width;
        return Wrap(
          spacing: 20,
          runSpacing: 18,
          children: [
            _FeatureBanner(
              width: cardWidth,
              image: 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?auto=format&fit=crop&w=900&q=80',
              tag: 'THE BRIDAL EDIT',
              title: 'For her forever look',
              onTap: () => onCollection('Bridal'),
            ),
            _FeatureBanner(
              width: cardWidth,
              image: 'https://images.unsplash.com/photo-1593030761757-71fae45fa0e7?auto=format&fit=crop&w=900&q=80',
              tag: 'THE GROOM EDIT',
              title: 'A moment made for him',
              onTap: () => onCollection('Groom'),
            ),
          ],
        );
      },
    );
  }
}

class _FeatureBanner extends StatelessWidget {
  const _FeatureBanner({
    required this.width,
    required this.image,
    required this.tag,
    required this.title,
    required this.onTap,
  });
  final double width;
  final String image;
  final String tag;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: width,
        height: 270,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFFD8C9B7),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _CoverImage(url: image, fit: BoxFit.cover),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  colors: [
                    Colors.black.withValues(alpha: .68),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Positioned(
              left: 24,
              bottom: 23,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tag,
                    style: const TextStyle(
                      color: Color(0xFFF2D4A8),
                      letterSpacing: 2,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontFamily: 'Georgia',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InspirationCard extends StatelessWidget {
  const _InspirationCard({required this.onInfo});
  final ValueChanged<String> onInfo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E8DE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 650;
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR WEDDING, IN COLOUR',
                style: TextStyle(
                  color: wine,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Start with a palette. Let everything else follow.',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 25,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Find tones that feel like you, then bring your people into the picture.',
                style: TextStyle(color: mutedInk),
              ),
              const SizedBox(height: 17),
              FilledButton.tonal(
                onPressed: () => onInfo('Gallery'),
                child: const Text('Gather inspiration'),
              ),
            ],
          );
          final swatches = Row(
            children: const [
              _PaletteDot(color: Color(0xFF9C4141)),
              SizedBox(width: 10),
              _PaletteDot(color: Color(0xFFE3B88C)),
              SizedBox(width: 10),
              _PaletteDot(color: Color(0xFF657563)),
              SizedBox(width: 10),
              _PaletteDot(color: Color(0xFFF5E7D5)),
              SizedBox(width: 10),
              _PaletteDot(color: Color(0xFFAE8663)),
            ],
          );
          return wide
              ? Row(
                  children: [
                    Expanded(child: copy),
                    const SizedBox(width: 32),
                    swatches,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [copy, const SizedBox(height: 20), swatches],
                );
        },
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.onInfo});
  final ValueChanged<String> onInfo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 22),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE8E1D9))),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 12,
        children: [
          const Text(
            'ATTIRRA  ·  WEDDING, BEAUTIFULLY WORN',
            style: TextStyle(fontSize: 10, letterSpacing: 1.6, color: mutedInk),
          ),
          Wrap(
            spacing: 4,
            children: [
              TextButton(
                onPressed: () => onInfo('Our story'),
                child: const Text('Our story'),
              ),
              TextButton(
                onPressed: () => onInfo('Gallery'),
                child: const Text('Gallery'),
              ),
              TextButton(
                onPressed: () => onInfo('Contact'),
                child: const Text('Contact'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExplorePage extends StatelessWidget {
  const _ExplorePage({
    required this.search,
    required this.category,
    required this.occasion,
    required this.colour,
    required this.onSearch,
    required this.onCategory,
    required this.onOccasion,
    required this.onColour,
    required this.favorites,
    required this.onFavorite,
    required this.onCustomize,
  });
  final String search;
  final String category;
  final String occasion;
  final String colour;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onCategory;
  final ValueChanged<String> onOccasion;
  final ValueChanged<String> onColour;
  final Set<String> favorites;
  final ValueChanged<Outfit> onFavorite;
  final ValueChanged<Map<String, String>> onCustomize;

  @override
  Widget build(BuildContext context) {
    final filtered = outfits.where((outfit) {
      final matchesSearch =
          search.isEmpty ||
          '${outfit.name} ${outfit.category} ${outfit.occasion} ${outfit.style}'
              .toLowerCase()
              .contains(search.toLowerCase());
      final matchesCategory =
          category == 'All looks' || outfit.category == category;
      final matchesOccasion =
          occasion == 'All occasions' || outfit.occasion == occasion;
      final matchesColour = colour == 'Any colour' || outfit.colour == colour;
      return matchesSearch &&
          matchesCategory &&
          matchesOccasion &&
          matchesColour;
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 44),
      children: [
        const _SectionHeading(
          eyebrow: 'THE WARDROBE',
          title: 'Find the look that feels like you',
          subtitle: 'A considered edit for every role, ritual and kind of celebration.',
        ),
        const SizedBox(height: 24),
        TextField(
          key: const ValueKey('outfit-search'),
          onChanged: onSearch,
          decoration: const InputDecoration(
            hintText: 'Search lehengas, sherwanis, occasions…',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterDropdown(
              label: 'Category',
              value: category,
              options: ['All looks', 'Bridal', 'Groom', 'Guest', 'Family'],
              onChanged: onCategory,
            ),
            _FilterDropdown(
              label: 'Occasion',
              value: occasion,
              options: [
                'All occasions',
                'Mehendi',
                'Sangeet',
                'Wedding',
                'Reception',
              ],
              onChanged: onOccasion,
            ),
            _FilterDropdown(
              label: 'Colour',
              value: colour,
              options: [
                'Any colour',
                'Rose',
                'Ivory',
                'Emerald',
                'Ruby',
                'Gold',
              ],
              onChanged: onColour,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          '${filtered.length} thoughtfully chosen looks',
          style: const TextStyle(color: mutedInk, fontSize: 13),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          const _EmptyState(
            icon: Icons.search_off,
            title: 'No looks just yet',
            message:
                'Try adjusting your filters or searching for another style.',
          )
        else
          _OutfitGrid(
            outfits: filtered,
            favorites: favorites,
            onFavorite: onFavorite,
            onCustomize: onCustomize,
          ),
        const SizedBox(height: 32),
        const _SectionHeading(
          eyebrow: 'THE DETAILS',
          title: 'The finishing touch',
          subtitle: 'Complete your outfit with jewellery, bags, footwear and hair accessories.',
        ),
        const SizedBox(height: 18),
        const _AccessoryRow(),
      ],
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        borderRadius: BorderRadius.circular(12),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        style: const TextStyle(color: ink, fontSize: 13),
        hint: Text(label),
        items: options
            .map(
              (option) => DropdownMenuItem(value: option, child: Text(option)),
            )
            .toList(),
        onChanged: (next) {
          if (next != null) onChanged(next);
        },
      ),
    );
  }
}

class _OutfitGrid extends StatelessWidget {
  const _OutfitGrid({
    required this.outfits,
    required this.favorites,
    required this.onFavorite,
    required this.onCustomize,
  });
  final List<Outfit> outfits;
  final Set<String> favorites;
  final ValueChanged<Outfit> onFavorite;
  final ValueChanged<Map<String, String>> onCustomize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth > 1050
            ? 4
            : constraints.maxWidth > 660
            ? 3
            : constraints.maxWidth > 420
            ? 2
            : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: outfits.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            crossAxisSpacing: 16,
            mainAxisSpacing: 17,
            childAspectRatio: count == 1 ? .78 : .68,
          ),
          itemBuilder: (context, index) => _OutfitCard(
            outfit: outfits[index],
            isFavorite: favorites.contains(outfits[index].id),
            onFavorite: () => onFavorite(outfits[index]),
            onCustomize: onCustomize,
          ),
        );
      },
    );
  }
}

class _OutfitCard extends StatelessWidget {
  const _OutfitCard({
    required this.outfit,
    required this.isFavorite,
    required this.onFavorite,
    required this.onCustomize,
  });
  final Outfit outfit;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final ValueChanged<Map<String, String>> onCustomize;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: Color(0xFFEDE7E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 7,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _CoverImage(url: outfit.image, fit: BoxFit.cover),
                Positioned(left: 11, top: 11, child: _Tag(label: outfit.tag)),
                Positioned(
                  right: 7,
                  top: 7,
                  child: IconButton.filledTonal(
                    tooltip: isFavorite
                        ? 'Remove from wishlist'
                        : 'Add to wishlist',
                    onPressed: onFavorite,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: .92),
                    ),
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? wine : ink,
                      size: 19,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, 10, 13, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    outfit.category.toUpperCase(),
                    style: const TextStyle(
                      color: gold,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      fontSize: 9,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    outfit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${outfit.occasion}  ·  ${outfit.colour}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: mutedInk, fontSize: 10),
                        ),
                      ),
                      InkWell(
                        onTap: () =>
                            showOutfitDialog(context, outfit, onCustomize),
                        child: const Text(
                          'Style it  ↗',
                          style: TextStyle(
                            color: wine,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void showOutfitDialog(
  BuildContext context,
  Outfit outfit,
  ValueChanged<Map<String, String>> onSave,
) {
  showDialog<void>(
    context: context,
    builder: (context) => _CustomizerDialog(outfit: outfit, onSave: onSave),
  );
}

class _CustomizerDialog extends StatefulWidget {
  const _CustomizerDialog({required this.outfit, required this.onSave});
  final Outfit outfit;
  final ValueChanged<Map<String, String>> onSave;

  @override
  State<_CustomizerDialog> createState() => _CustomizerDialogState();
}

class _CustomizerDialogState extends State<_CustomizerDialog> {
  late String _selectedColour = widget.outfit.colour;
  String _selectedStyle = 'Classic';

  @override
  Widget build(BuildContext context) {
    final swatches = {
      'Rose': const Color(0xFFB55B66),
      'Ivory': const Color(0xFFF0E7D6),
      'Emerald': const Color(0xFF38664F),
      'Ruby': const Color(0xFF8F2E3B),
      'Gold': const Color(0xFFC19A54),
      'Blush': const Color(0xFFDDA4A2),
    };
    return AlertDialog(
      title: Text(
        'Make it yours',
        style: const TextStyle(fontFamily: 'Georgia'),
      ),
      content: SizedBox(
        width: 410,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.outfit.name, style: const TextStyle(color: mutedInk)),
              const SizedBox(height: 22),
              const Text(
                'Choose a colour',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 9,
                children: swatches.entries
                    .map(
                      (entry) => InkWell(
                        onTap: () =>
                            setState(() => _selectedColour = entry.key),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColour == entry.key
                                  ? wine
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 17,
                            backgroundColor: entry.value,
                            child: _selectedColour == entry.key
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 17,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 22),
              const Text(
                'Choose a style',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['Classic', 'Contemporary', 'Regal']
                    .map(
                      (style) => ChoiceChip(
                        label: Text(style),
                        selected: _selectedStyle == style,
                        onSelected: (_) =>
                            setState(() => _selectedStyle = style),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4EEE7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Pairs beautifully with ${widget.outfit.accessory}.',
                  style: const TextStyle(color: mutedInk),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            widget.onSave({
              'outfit': widget.outfit.name,
              'colour': _selectedColour,
              'style': _selectedStyle,
              'image': widget.outfit.image,
            });
            Navigator.pop(context);
          },
          child: const Text('Save design'),
        ),
      ],
    );
  }
}

class _AccessoryRow extends StatelessWidget {
  const _AccessoryRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: const [
        _AccessoryChip(
          icon: Icons.auto_awesome,
          label: 'Polki & kundan jewellery',
        ),
        _AccessoryChip(
          icon: Icons.shopping_bag_outlined,
          label: 'Embroidered potli bags',
        ),
        _AccessoryChip(
          icon: Icons.snowshoeing,
          label: 'Juttis & occasion heels',
        ),
        _AccessoryChip(
          icon: Icons.spa_outlined,
          label: 'Hair & floral adornments',
        ),
      ],
    );
  }
}

class _AccessoryChip extends StatelessWidget {
  const _AccessoryChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(icon, size: 17, color: wine),
    label: Text(label, style: const TextStyle(fontSize: 12)),
    backgroundColor: Colors.white,
    side: const BorderSide(color: Color(0xFFEDE7E0)),
  );
}

class _PlannerPage extends StatelessWidget {
  const _PlannerPage({
    required this.checkedItems,
    required this.eventPlans,
    required this.onChecklist,
    required this.onTab,
    required this.onSaveEventPlan,
  });
  final List<bool> checkedItems;
  final Map<String, Map<String, String>> eventPlans;
  final void Function(int, bool) onChecklist;
  final ValueChanged<int> onTab;
  final void Function(String, Map<String, String>) onSaveEventPlan;

  @override
  Widget build(BuildContext context) {
    final complete = checkedItems.where((value) => value).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
      children: [
        const _SectionHeading(
          eyebrow: 'YOUR CELEBRATION, IN ORDER',
          title: 'The occasion planner',
          subtitle: 'A thoughtful wardrobe plan, from the first ceremony to the final farewell.',
        ),
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFECE5DC)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Wedding preparation checklist',
                      style: TextStyle(fontFamily: 'Georgia', fontSize: 21),
                    ),
                  ),
                  Text(
                    '$complete / ${checklistItems.length}',
                    style: const TextStyle(
                      color: wine,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: complete / checklistItems.length,
                  minHeight: 7,
                  color: wine,
                  backgroundColor: const Color(0xFFF0E8E2),
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(
                checklistItems.length,
                (index) => Material(
                  color: Colors.white,
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: checkedItems[index],
                    onChanged: (value) => onChecklist(index, value ?? false),
                    title: Text(
                      checklistItems[index],
                      style: TextStyle(
                        fontSize: 14,
                        color: checkedItems[index] ? mutedInk : ink,
                        decoration: checkedItems[index]
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        const _SectionHeading(
          eyebrow: 'A LOOK FOR EVERY RITUAL',
          title: 'Plan by occasion',
          subtitle: 'Keep every celebration distinct, and every look unmistakably yours.',
        ),
        const SizedBox(height: 18),
        ...occasionPlans.map(
          (plan) => _PlanRow(
            plan: plan,
            savedPlan: eventPlans[plan.name] ?? const {},
            onExplore: () => onTab(1),
            onSave: (assignment) => onSaveEventPlan(plan.name, assignment),
          ),
        ),
        const SizedBox(height: 27),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF2E7E1),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'COORDINATE YOUR PEOPLE',
                style: TextStyle(
                  color: wine,
                  letterSpacing: 1.6,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Two looks, one lovely story.',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 23),
              ),
              const SizedBox(height: 7),
              const Text(
                'Bring bride and groom colours together, then find a family palette that feels beautifully in sync.',
                style: TextStyle(color: mutedInk),
              ),
              const SizedBox(height: 15),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => onTab(3),
                    icon: const Icon(Icons.favorite_border),
                    label: const Text('Couple matching'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => onTab(3),
                    icon: const Icon(Icons.groups_outlined),
                    label: const Text('Family collection'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanRow extends StatefulWidget {
  const _PlanRow({
    required this.plan,
    required this.savedPlan,
    required this.onExplore,
    required this.onSave,
  });
  final OccasionPlan plan;
  final Map<String, String> savedPlan;
  final VoidCallback onExplore;
  final ValueChanged<Map<String, String>> onSave;

  @override
  State<_PlanRow> createState() => _PlanRowState();
}

class _PlanRowState extends State<_PlanRow> {
  late String _outfit = _resolve(
    widget.savedPlan['outfit'],
    outfits.map((outfit) => outfit.name).toList(),
    outfits.first.name,
  );
  late String _accessory = _resolve(
    widget.savedPlan['accessory'],
    outfits.map((outfit) => outfit.accessory).toSet().toList(),
    outfits.first.accessory,
  );
  late String _palette = _resolve(
    widget.savedPlan['palette'],
    palettes.map((palette) => palette.name).toList(),
    palettes.first.name,
  );

  String _resolve(String? selected, List<String> options, String fallback) {
    return selected != null && options.contains(selected) ? selected : fallback;
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: const Color(0xFFECE5DC)),
    ),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: ExpansionTile(
        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: widget.plan.tint,
            shape: BoxShape.circle,
          ),
          child: Icon(widget.plan.icon, color: widget.plan.accent, size: 20),
        ),
        title: Text(
          widget.plan.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          widget.savedPlan.isEmpty
              ? widget.plan.note
              : 'Outfit: ${widget.savedPlan['outfit']}',
          style: const TextStyle(color: mutedInk, fontSize: 12),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _PlannerSelect(
            label: 'Outfit',
            value: _outfit,
            options: outfits.map((outfit) => outfit.name).toList(),
            onChanged: (value) => setState(() => _outfit = value),
          ),
          const SizedBox(height: 10),
          _PlannerSelect(
            label: 'Accessory & jewellery',
            value: _accessory,
            options: outfits.map((outfit) => outfit.accessory).toSet().toList(),
            onChanged: (value) => setState(() => _accessory = value),
          ),
          const SizedBox(height: 10),
          _PlannerSelect(
            label: 'Colour palette',
            value: _palette,
            options: palettes.map((palette) => palette.name).toList(),
            onChanged: (value) => setState(() => _palette = value),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                onPressed: widget.onExplore,
                child: const Text('Explore outfits'),
              ),
              const Spacer(),
              FilledButton.icon(
                key: ValueKey('save-event-${widget.plan.name}'),
                onPressed: () => widget.onSave({
                  'outfit': _outfit,
                  'accessory': _accessory,
                  'palette': _palette,
                }),
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Save event look'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _PlannerSelect extends StatelessWidget {
  const _PlannerSelect({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    key: ValueKey('$label-$value'),
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: options
        .map((option) => DropdownMenuItem(value: option, child: Text(option)))
        .toList(),
    onChanged: (next) {
      if (next != null) onChanged(next);
    },
  );
}

class _StyleDnaPage extends StatefulWidget {
  const _StyleDnaPage({
    required this.profile,
    required this.onSave,
    required this.onOpenComposer,
  });
  final Map<String, String> profile;
  final ValueChanged<Map<String, String>> onSave;
  final VoidCallback onOpenComposer;

  @override
  State<_StyleDnaPage> createState() => _StyleDnaPageState();
}

class _StyleDnaPageState extends State<_StyleDnaPage> {
  late final Map<String, String> _values = Map.of(widget.profile);

  Widget _choiceField(String key, String label) {
    final options = styleDnaOptions[key]!;
    return DropdownButtonFormField<String>(
      key: ValueKey('style-dna-$key'),
      initialValue: _values[key],
      decoration: InputDecoration(labelText: label),
      items: options
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: (value) {
        if (value != null) setState(() => _values[key] = value);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorPalette = palettes.firstWhere(
      (palette) => palette.colours.any(
        (color) => color.$1.toLowerCase() == _values['colour']!.toLowerCase(),
      ),
      orElse: () => palettes.first,
    );
    final suggestedLook = outfits.firstWhere(
      (outfit) => outfit.colour == _values['colour'],
      orElse: () => outfits.first,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
      children: [
        const _SectionHeading(
          eyebrow: 'ATTIRRA STYLE DNA',
          title: 'A style direction that starts with you',
          subtitle: 'Tell us what matters to you; adjust these preferences whenever your plans change.',
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFECE5DC)),
          ),
          child: Column(
            children: [
              _choiceField('tradition', 'Cultural tradition'),
              const SizedBox(height: 12),
              _choiceField('region', 'Wedding region'),
              const SizedBox(height: 12),
              _choiceField('occasion', 'Main occasion'),
              const SizedBox(height: 12),
              _choiceField('style', 'Style direction'),
              const SizedBox(height: 12),
              _choiceField('colour', 'Preferred colour'),
              const SizedBox(height: 12),
              _choiceField('jewellery', 'Jewellery preference'),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => widget.onSave(Map.of(_values)),
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('Save my Style DNA'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF2E9E1),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR STYLE STARTING POINT',
                style: TextStyle(
                  color: wine,
                  letterSpacing: 1.6,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                '${_values['style']} · ${_values['tradition']} inspiration',
                style: const TextStyle(fontFamily: 'Georgia', fontSize: 23),
              ),
              const SizedBox(height: 5),
              Text(
                '${_values['region']} · ${_values['occasion']} · ${_values['colour']}',
                style: const TextStyle(color: mutedInk),
              ),
              const SizedBox(height: 17),
              _PaletteComparisonCard(palette: colorPalette),
              const SizedBox(height: 12),
              Text(
                'Outfit starting point: ${suggestedLook.name} · jewellery direction: ${_values['jewellery']}.',
                style: const TextStyle(color: mutedInk),
              ),
              const SizedBox(height: 12),
              const Text(
                'Suggestions are generated by a small on-device ruleset, not AI. Regional details are inspiration only; confirm personal and ceremonial choices with family or a trusted artisan.',
                style: TextStyle(color: mutedInk, fontSize: 11, height: 1.5),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: widget.onOpenComposer,
                icon: const Icon(Icons.design_services_outlined),
                label: const Text('Compose a complete look'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CulturalStudioPage extends StatelessWidget {
  const _CulturalStudioPage();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
    children: [
      const _SectionHeading(
        eyebrow: 'CULTURAL INTELLIGENCE STUDIO',
        title: 'Regional inspiration, thoughtfully explored',
        subtitle: 'A starting point for conversation—not a rulebook for how anyone should dress.',
      ),
      const SizedBox(height: 22),
      ...culturalGuides.map((guide) => _CulturalGuideCard(guide: guide)),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF2E9E1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'South Indian and regional wedding traditions are diverse across religion, caste, language, locality, and family. These examples are broad attire inspiration, not claims about what every community wears. Please confirm ritual-specific choices with the couple, elders, or a knowledgeable local artisan.',
          style: TextStyle(color: mutedInk, height: 1.6),
        ),
      ),
    ],
  );
}

class _CulturalGuideCard extends StatelessWidget {
  const _CulturalGuideCard({required this.guide});
  final CulturalGuide guide;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFECE5DC)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFF2E9E1),
              child: Icon(guide.icon, color: wine),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                guide.region,
                style: const TextStyle(fontFamily: 'Georgia', fontSize: 21),
              ),
            ),
            const _Tag(label: 'INSPIRATION'),
          ],
        ),
        const SizedBox(height: 12),
        Text(guide.description, style: const TextStyle(color: mutedInk)),
        const SizedBox(height: 10),
        _CultureDetail(label: 'Attire ideas', text: guide.attire),
        _CultureDetail(label: 'Adornment', text: guide.adornment),
        _CultureDetail(label: 'Styling note', text: guide.note),
      ],
    ),
  );
}

class _CultureDetail extends StatelessWidget {
  const _CultureDetail({required this.label, required this.text});
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: RichText(
      text: TextSpan(
        style: const TextStyle(color: mutedInk, height: 1.45, fontSize: 12),
        children: [
          TextSpan(
            text: '$label · ',
            style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
          TextSpan(text: text),
        ],
      ),
    ),
  );
}

class _LookComposerPage extends StatefulWidget {
  const _LookComposerPage({
    required this.styleProfile,
    required this.onSaveDesign,
    required this.onCopySummary,
  });
  final Map<String, String> styleProfile;
  final ValueChanged<Map<String, String>> onSaveDesign;
  final ValueChanged<String> onCopySummary;

  @override
  State<_LookComposerPage> createState() => _LookComposerPageState();
}

class _LookComposerPageState extends State<_LookComposerPage> {
  String _outfitId = outfits.first.name;
  String _companionId = outfits[1].name;
  String _garment = garmentOptions.first;
  String _occasion = styleDnaDefaults['occasion']!;
  String _jewellery = styleDnaDefaults['jewellery']!;
  int _paletteIndex = 0;
  bool _generated = false;
  bool _saved = false;

  Outfit get _outfit => outfits.firstWhere((item) => item.name == _outfitId);
  Outfit get _companion =>
      outfits.firstWhere((item) => item.name == _companionId);
  Palette get _palette => palettes[_paletteIndex];

  Widget _select(
    String key,
    String label,
    String current,
    List<String> options,
    ValueChanged<String> onChanged, {
    String Function(String)? labelFor,
  }) {
    return DropdownButtonFormField<String>(
      key: ValueKey('composer-$key'),
      initialValue: current,
      decoration: InputDecoration(labelText: label),
      items: options
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(labelFor?.call(item) ?? item),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value == null) return;
        setState(() {
          onChanged(value);
          _generated = false;
          _saved = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = calculateMatchScore(
      outfit: _outfit,
      companion: _companion,
      occasion: _occasion,
      jewellery: _jewellery,
      palette: _palette,
      styleProfile: widget.styleProfile,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
      children: [
        const _SectionHeading(
          eyebrow: 'WEDDING LOOK COMPOSER',
          title: 'Bring the whole look together',
          subtitle: 'Combine an outfit, occasion, jewellery and palette. Add a partner or family look to check coordination.',
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFECE5DC)),
          ),
          child: Column(
            children: [
              _select(
                'garment',
                'Garment direction',
                _garment,
                garmentOptions,
                (value) => _garment = value,
              ),
              const SizedBox(height: 12),
              _select(
                'outfit',
                'Main outfit inspiration',
                _outfitId,
                outfits.map((item) => item.name).toList(),
                (value) {
                  _outfitId = value;
                  if (_companionId == value) {
                    _companionId = outfits
                        .firstWhere((item) => item.name != value)
                        .name;
                  }
                },
              ),
              const SizedBox(height: 12),
              _select(
                'occasion',
                'Wedding occasion',
                _occasion,
                styleDnaOptions['occasion']!,
                (value) => _occasion = value,
              ),
              const SizedBox(height: 12),
              _select(
                'palette',
                'Colour harmony',
                '$_paletteIndex',
                List.generate(palettes.length, (index) => '$index'),
                (value) => _paletteIndex = int.parse(value),
                labelFor: (value) => palettes[int.parse(value)].name,
              ),
              const SizedBox(height: 12),
              _select(
                'jewellery',
                'Jewellery direction',
                _jewellery,
                styleDnaOptions['jewellery']!,
                (value) => _jewellery = value,
              ),
              const SizedBox(height: 12),
              _select(
                'companion',
                'Partner or family outfit',
                _companionId,
                outfits
                    .where((item) => item.name != _outfitId)
                    .map((item) => item.name)
                    .toList(),
                (value) => _companionId = value,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('generate-look'),
                  onPressed: () => setState(() {
                    _generated = true;
                    _saved = false;
                  }),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Generate my look'),
                ),
              ),
            ],
          ),
        ),
        if (_generated) ...[
          const SizedBox(height: 22),
          _LookResultCard(
            outfit: _outfit,
            companion: _companion,
            garment: _garment,
            occasion: _occasion,
            jewellery: _jewellery,
            palette: _palette,
            report: report,
            saved: _saved,
            onSave: () {
              if (_saved) return;
              widget.onSaveDesign({
                'outfit': _outfit.name,
                'image': _outfit.image,
                'colour': _outfit.colour,
                'style': widget.styleProfile['style'] ?? 'Traditional',
                'garment': _garment,
                'occasion': _occasion,
                'jewellery': _jewellery,
                'companion': _companion.name,
                'palette': _palette.name,
                'score': '${report.total}',
              });
              setState(() => _saved = true);
            },
            onEdit: () => setState(() {
              _generated = false;
              _saved = false;
            }),
            onDelete: () {
              setState(() {
                _generated = false;
                _saved = false;
              });
              AttirraNotice.show(
                context,
                AttirraNoticeType.information,
                'The current look preview was cleared.',
              );
            },
            onCopy: () => widget.onCopySummary(
              '$_garment · ${_outfit.name}\n'
              'Occasion: $_occasion\n'
              'Colour: ${_outfit.colour} · ${_palette.name}\n'
              'Jewellery: $_jewellery\n'
              'Coordinates with: ${_companion.name}\n'
              'ATTIRRA MatchScore: ${report.total}/100 (coordination only)',
            ),
          ),
        ],
      ],
    );
  }
}

class _LookResultCard extends StatelessWidget {
  const _LookResultCard({
    required this.outfit,
    required this.companion,
    required this.garment,
    required this.occasion,
    required this.jewellery,
    required this.palette,
    required this.report,
    required this.onSave,
    required this.saved,
    required this.onEdit,
    required this.onDelete,
    required this.onCopy,
  });
  final Outfit outfit;
  final Outfit companion;
  final String garment;
  final String occasion;
  final String jewellery;
  final Palette palette;
  final MatchReport report;
  final VoidCallback onSave;
  final bool saved;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 250,
          width: double.infinity,
          child: _CoverImage(url: outfit.image, fit: BoxFit.cover),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        '$garment · ${outfit.name}',
        style: const TextStyle(fontFamily: 'Georgia', fontSize: 24),
      ),
      const SizedBox(height: 6),
      Text(
        '$occasion · ${outfit.colour} · $jewellery',
        style: const TextStyle(color: mutedInk),
      ),
      const SizedBox(height: 6),
      Text(
        'Coordinates with ${companion.name} using ${palette.mood.toLowerCase()}.',
        style: const TextStyle(color: mutedInk),
      ),
      const SizedBox(height: 15),
      _MatchScoreCard(report: report),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            onPressed: saved ? null : onSave,
            icon: Icon(
              saved ? Icons.bookmark_added : Icons.bookmark_add_outlined,
            ),
            label: Text(saved ? 'Look saved' : 'Save complete look'),
          ),
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit look'),
          ),
          OutlinedButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Clear preview'),
          ),
          OutlinedButton.icon(
            onPressed: onCopy,
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copy / share summary'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      const Text(
        'This look board is assembled from the local Attirra catalog. Compare both looks above. It is not AI-generated, a cultural-authenticity assessment, or a measure of beauty. PDF download and direct share are not configured.',
        style: TextStyle(color: mutedInk, fontSize: 11, height: 1.5),
      ),
    ],
  );
}

class _MatchScoreCard extends StatelessWidget {
  const _MatchScoreCard({required this.report});
  final MatchReport report;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFF3ECE5),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'ATTIRRA MatchScore',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 21),
              ),
            ),
            Text(
              '${report.total}/100',
              style: const TextStyle(
                color: wine,
                fontWeight: FontWeight.w700,
                fontSize: 19,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'A coordination aid—not a measure of beauty or cultural authenticity.',
          style: TextStyle(color: mutedInk, fontSize: 11),
        ),
        const SizedBox(height: 14),
        ...report.components.map(
          (component) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        component.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      '${component.score}',
                      style: const TextStyle(
                        color: wine,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                LinearProgressIndicator(
                  value: component.score / 100,
                  minHeight: 5,
                  color: wine,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 4),
                Text(
                  component.explanation,
                  style: const TextStyle(color: mutedInk, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class MatchComponent {
  const MatchComponent(this.label, this.score, this.explanation);
  final String label;
  final int score;
  final String explanation;
}

class MatchReport {
  const MatchReport(this.total, this.components);
  final int total;
  final List<MatchComponent> components;
}

MatchReport calculateMatchScore({
  required Outfit outfit,
  required Outfit companion,
  required String occasion,
  required String jewellery,
  required Palette palette,
  required Map<String, String> styleProfile,
}) {
  final paletteNames = palette.colours
      .map((item) => item.$1.toLowerCase())
      .toList();
  final primaryColour = outfit.colour.toLowerCase();
  final companionColour = companion.colour.toLowerCase();
  final paletteMatchesPrimary = paletteNames.any(
    (name) => name.contains(primaryColour),
  );
  final paletteMatchesBoth =
      paletteMatchesPrimary &&
      paletteNames.any((name) => name.contains(companionColour));
  final colourScore = paletteMatchesPrimary ? 96 : 72;
  final occasionScore = outfit.occasion.toLowerCase() == occasion.toLowerCase()
      ? 96
      : 68;
  final tradition = styleProfile['tradition'] ?? 'Not sure yet';
  final cultureScore = outfit.culturalRegions.contains(tradition) ? 96 : 70;
  final jewelleryScore = _jewelleryMatch(outfit.accessory, jewellery);
  final coupleScore = primaryColour == companionColour
      ? 96
      : paletteMatchesBoth
      ? 91
      : paletteMatchesPrimary
      ? 80
      : 66;
  final components = [
    MatchComponent(
      'Colour harmony',
      colourScore,
      paletteMatchesPrimary
          ? 'The palette includes the main outfit colour, ${outfit.colour}.'
          : 'The palette does not include ${outfit.colour}; try another harmony.',
    ),
    MatchComponent(
      'Occasion suitability',
      occasionScore,
      occasionScore > 90
          ? 'This look is catalogued for ${outfit.occasion}.'
          : 'This look is catalogued for ${outfit.occasion}, not $occasion.',
    ),
    MatchComponent(
      'Cultural context',
      cultureScore,
      outfit.culturalRegions.contains(tradition)
          ? 'The catalog has a reviewed $tradition inspiration tag.'
          : 'No verified regional tag is set for this catalog item. Confirm details with family or a trusted artisan.',
    ),
    MatchComponent(
      'Jewellery coordination',
      jewelleryScore,
      'Compared your $jewellery preference with the catalog accessory notes.',
    ),
    MatchComponent(
      'Couple / family coordination',
      coupleScore,
      primaryColour == companionColour
          ? 'Both looks share ${outfit.colour}; consider using different silhouettes or details.'
          : paletteMatchesBoth
          ? 'The selected harmony includes both ${outfit.colour} and ${companion.colour}.'
          : 'The looks have distinct colours; use the palette as a starting point to refine them.',
    ),
  ];
  final weightedScore =
      colourScore * .22 +
      occasionScore * .20 +
      cultureScore * .18 +
      jewelleryScore * .16 +
      coupleScore * .24;
  return MatchReport(weightedScore.round(), components);
}

int _jewelleryMatch(String accessory, String preference) {
  final accessoryText = accessory.toLowerCase();
  final preferenceText = preference.toLowerCase();
  final matches = switch (preferenceText) {
    final value when value.contains('polki') =>
      accessoryText.contains('polki') || accessoryText.contains('kundan'),
    final value when value.contains('temple') =>
      accessoryText.contains('temple') || accessoryText.contains('antique'),
    final value when value.contains('pearl') => accessoryText.contains('pearl'),
    _ =>
      accessoryText.contains('delicate') ||
          accessoryText.contains('diamond') ||
          accessoryText.contains('minimal'),
  };
  return matches ? 94 : 74;
}

class _PalettePage extends StatefulWidget {
  const _PalettePage({
    required this.index,
    required this.savedPaletteIds,
    required this.onGenerate,
    required this.onToggleSaved,
  });
  final int index;
  final Set<int> savedPaletteIds;
  final VoidCallback onGenerate;
  final ValueChanged<int> onToggleSaved;

  @override
  State<_PalettePage> createState() => _PalettePageState();
}

class _PalettePageState extends State<_PalettePage> {
  final Set<int> _comparedIds = {};

  @override
  Widget build(BuildContext context) {
    final paletteIndex = widget.index % palettes.length;
    final palette = palettes[paletteIndex];
    final savedIds = widget.savedPaletteIds.toList()..sort();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
      children: [
        const _SectionHeading(
          eyebrow: 'THE COLOUR STUDIO',
          title: 'A palette that feels like you',
          subtitle: 'Find a harmony for your wedding, your outfits and your favourite people.',
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: const Color(0xFFECE5DC)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          palette.name.toUpperCase(),
                          style: const TextStyle(
                            color: gold,
                            letterSpacing: 1.8,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          palette.mood,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => widget.onToggleSaved(paletteIndex),
                    icon: Icon(
                      widget.savedPaletteIds.contains(paletteIndex)
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                    ),
                    tooltip: widget.savedPaletteIds.contains(paletteIndex)
                        ? 'Remove saved palette'
                        : 'Save palette',
                  ),
                  IconButton.filledTonal(
                    onPressed: widget.onGenerate,
                    icon: const Icon(Icons.auto_awesome),
                    tooltip: 'Generate another palette',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 130,
                child: Row(
                  children: List.generate(
                    palette.colours.length,
                    (i) => Expanded(
                      child: Container(
                        margin: EdgeInsets.only(
                          right: i == palette.colours.length - 1 ? 0 : 7,
                        ),
                        decoration: BoxDecoration(
                          color: palette.colours[i].$2,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: .22),
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(12),
                              ),
                            ),
                            child: Text(
                              palette.colours[i].$1,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 17),
              Text(
                palette.description,
                style: const TextStyle(color: mutedInk),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: widget.onGenerate,
                icon: const Icon(Icons.shuffle),
                label: const Text('Generate another harmony'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        const _SectionHeading(
          eyebrow: 'YOUR COLOUR VAULT',
          title: 'Save and compare',
          subtitle: 'Keep up to two harmonies in view while you decide.',
        ),
        const SizedBox(height: 12),
        if (savedIds.isEmpty)
          const _EmptyState(
            icon: Icons.bookmark_border,
            title: 'Your colour vault is waiting',
            message: 'Save a palette above to compare it with another harmony.',
          )
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: savedIds.map((id) {
              return FilterChip(
                label: Text(palettes[id].name),
                selected: _comparedIds.contains(id),
                onSelected: (selected) {
                  setState(() {
                    if (!selected) {
                      _comparedIds.remove(id);
                    } else {
                      if (_comparedIds.length == 2) {
                        _comparedIds.remove(_comparedIds.first);
                      }
                      _comparedIds.add(id);
                    }
                  });
                },
              );
            }).toList(),
          ),
          if (_comparedIds.length == 2) ...[
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final selected = _comparedIds.toList()..sort();
                final cards = selected
                    .map((id) => _PaletteComparisonCard(palette: palettes[id]))
                    .toList();
                if (constraints.maxWidth < 600) {
                  return Column(
                    children: [cards[0], const SizedBox(height: 10), cards[1]],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: 12),
                    Expanded(child: cards[1]),
                  ],
                );
              },
            ),
          ],
        ],
        const SizedBox(height: 30),
        const _SectionHeading(
          eyebrow: 'MADE TOGETHER',
          title: 'Let your colours find each other',
          subtitle: 'A simple starting point for coordinated couple and family looks.',
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoColumn = constraints.maxWidth > 650;
            final cards = [
              _PaletteSuggestion(
                title: 'The couple edit',
                subtitle: 'Pair a hero shade with a softer companion for a balanced bride-and-groom story.',
                icon: Icons.favorite_border,
                colours: [
                  const Color(0xFF903F47),
                  const Color(0xFFD5B67C),
                  const Color(0xFFF2E7D6),
                ],
              ),
              _PaletteSuggestion(
                title: 'The family edit',
                subtitle: 'Give everyone room to shine with a shared palette of complementary tones.',
                icon: Icons.groups_outlined,
                colours: [
                  const Color(0xFF536B59),
                  const Color(0xFFC58C6C),
                  const Color(0xFFD5C19A),
                ],
              ),
            ];
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: cards
                  .map(
                    (card) => SizedBox(
                      width: twoColumn
                          ? (constraints.maxWidth - 14) / 2
                          : constraints.maxWidth,
                      child: card,
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 29),
        const _SectionHeading(
          eyebrow: 'A LITTLE EXTRA SPARKLE',
          title: 'Jewellery that belongs',
          subtitle: 'Start with the neckline and mood; then let the details do their thing.',
        ),
        const SizedBox(height: 12),
        const _AccessoryRow(),
      ],
    );
  }
}

class _PaletteSuggestion extends StatelessWidget {
  const _PaletteSuggestion({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colours,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colours;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFECE5DC)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: wine),
            const SizedBox(width: 9),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 8),
        Text(subtitle, style: const TextStyle(color: mutedInk, fontSize: 12)),
        const SizedBox(height: 14),
        Row(
          children: colours.map((color) {
            return Expanded(
              child: Container(
                height: 26,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    ),
  );
}

class _PaletteComparisonCard extends StatelessWidget {
  const _PaletteComparisonCard({required this.palette});
  final Palette palette;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFECE5DC)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(palette.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          palette.mood,
          style: const TextStyle(color: mutedInk, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Row(
          children: palette.colours
              .map(
                (item) => Expanded(
                  child: Container(
                    height: 24,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: item.$2,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    ),
  );
}

class _SavedPage extends StatelessWidget {
  const _SavedPage({
    required this.favorites,
    required this.designs,
    required this.onFavorite,
    required this.onCustomize,
    required this.onDeleteDesign,
  });
  final Set<String> favorites;
  final List<Map<String, String>> designs;
  final ValueChanged<Outfit> onFavorite;
  final ValueChanged<Map<String, String>> onCustomize;
  final ValueChanged<Map<String, String>> onDeleteDesign;

  @override
  Widget build(BuildContext context) {
    final savedOutfits = outfits
        .where((outfit) => favorites.contains(outfit.id))
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
      children: [
        const _SectionHeading(
          eyebrow: 'YOUR PERSONAL EDIT',
          title: 'Saved for the celebration',
          subtitle:
              'Keep all the looks and little ideas you want to come back to.',
        ),
        const SizedBox(height: 25),
        Text(
          'Wishlist  ·  ${savedOutfits.length}',
          style: const TextStyle(fontFamily: 'Georgia', fontSize: 22),
        ),
        const SizedBox(height: 13),
        if (savedOutfits.isEmpty)
          const _EmptyState(
            icon: Icons.favorite_border,
            title: 'Your wishlist is waiting',
            message: 'Tap the heart on any look to keep it close.',
          )
        else
          _OutfitGrid(
            outfits: savedOutfits,
            favorites: favorites,
            onFavorite: onFavorite,
            onCustomize: onCustomize,
          ),
        const SizedBox(height: 28),
        Text(
          'Saved designs  ·  ${designs.length}',
          style: const TextStyle(fontFamily: 'Georgia', fontSize: 22),
        ),
        const SizedBox(height: 13),
        if (designs.isEmpty)
          const _EmptyState(
            icon: Icons.design_services_outlined,
            title: 'Your designs will live here',
            message:
                'Choose a look, make it yours, and save your colour and style.',
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final count = constraints.maxWidth > 700
                  ? 3
                  : constraints.maxWidth > 420
                  ? 2
                  : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: designs.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: count,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: .75,
                ),
                itemBuilder: (context, index) => _SavedDesignCard(
                  design: designs[index],
                  onDelete: () => _confirmDeleteDesign(
                    context,
                    designs[index],
                    onDeleteDesign,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

Future<void> _confirmDeleteDesign(
  BuildContext context,
  Map<String, String> design,
  ValueChanged<Map<String, String>> onDelete,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Remove this saved design?'),
      content: const Text('This removes the design from this device only.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Keep it'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  if (confirmed == true) onDelete(design);
}

class _SavedDesignCard extends StatelessWidget {
  const _SavedDesignCard({required this.design, required this.onDelete});
  final Map<String, String> design;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFECE5DC)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _CoverImage(url: design['image'] ?? '', fit: BoxFit.cover),
              Positioned(
                left: 10,
                top: 10,
                child: _Tag(label: design['colour'] ?? ''),
              ),
              Positioned(
                right: 7,
                top: 7,
                child: IconButton.filledTonal(
                  tooltip: 'Delete saved design',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                design['outfit'] ?? 'Saved look',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                '${design['style'] ?? 'Classic'} style',
                style: const TextStyle(color: mutedInk, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MorePage extends StatelessWidget {
  const _MorePage({
    required this.name,
    required this.email,
    required this.onInfo,
    required this.onTab,
    required this.onSaveProfile,
    required this.styleProfile,
  });
  final String name;
  final String email;
  final ValueChanged<String> onInfo;
  final ValueChanged<int> onTab;
  final void Function(String, String) onSaveProfile;
  final Map<String, String> styleProfile;

  @override
  Widget build(BuildContext context) {
    if (name.isNotEmpty && email.isNotEmpty) {
      return _ProfilePage(
        name: name,
        email: email,
        onSaveProfile: onSaveProfile,
        onInfo: onInfo,
        onTab: onTab,
        styleProfile: styleProfile,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
      children: [
        const _SectionHeading(
          eyebrow: 'YOUR ATTIRRA',
          title: 'A little more, just for you',
          subtitle: 'Sign in to keep your inspiration close, or explore the world behind Attirra.',
        ),
        const SizedBox(height: 23),
        _AuthCard(onSaveProfile: onSaveProfile),
        const SizedBox(height: 22),
        _MoreLink(
          title: 'Inspiration gallery',
          description: 'A moodboard for the moments that matter.',
          icon: Icons.photo_library_outlined,
          onTap: () => onInfo('Gallery'),
        ),
        _MoreLink(
          title: 'Our story',
          description:
              'Thoughtful Indian wedding style, with you at the heart.',
          icon: Icons.auto_awesome_outlined,
          onTap: () => onInfo('Our story'),
        ),
        _MoreLink(
          title: 'Contact & feedback',
          description: 'Have an idea or a question? We would love to hear it.',
          icon: Icons.chat_bubble_outline,
          onTap: () => onInfo('Contact'),
        ),
        _MoreLink(
          title: 'ATTIRRA Style DNA',
          description:
              'Save your cultural, occasion, colour, and style preferences.',
          icon: Icons.auto_awesome_outlined,
          onTap: () => onInfo('Style DNA'),
        ),
        _MoreLink(
          title: 'Cultural intelligence studio',
          description:
              'Explore regional inspiration with room for family traditions.',
          icon: Icons.temple_hindu_outlined,
          onTap: () => onInfo('Cultural studio'),
        ),
        _MoreLink(
          title: 'Wedding look composer',
          description:
              'Compose a look and review its explainable coordination score.',
          icon: Icons.design_services_outlined,
          onTap: () => onInfo('Look composer'),
        ),
        _MoreLink(
          title: 'All wedding studios',
          description: 'Open the wardrobe, beauty, invitation, theme, floral, and gift studios.',
          icon: Icons.dashboard_customize_outlined,
          onTap: () => onInfo('Studio collection'),
        ),
      ],
    );
  }
}

class _AuthCard extends StatefulWidget {
  const _AuthCard({required this.onSaveProfile});
  final void Function(String, String) onSaveProfile;

  @override
  State<_AuthCard> createState() => _AuthCardState();
}

class _AuthCardState extends State<_AuthCard> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signup = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECE5DC)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _signup ? 'Create your Attirra profile' : 'Welcome back',
              style: const TextStyle(fontFamily: 'Georgia', fontSize: 23),
            ),
            const SizedBox(height: 5),
            const Text(
              'Your details stay on this device.',
              style: TextStyle(color: mutedInk, fontSize: 12),
            ),
            const SizedBox(height: 17),
            if (_signup) ...[
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Your name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) => (value == null || value.trim().length < 2)
                    ? 'Please enter your name.'
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(value.trim())) {
                  return 'Enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) => (value == null || value.length < 8)
                  ? 'Use at least 8 characters.'
                  : null,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  final name = _signup
                      ? _name.text.trim()
                      : _email.text.split('@').first;
                  widget.onSaveProfile(name, _email.text.trim());
                  ScaffoldMessenger.of(context).showSnackBar(
                    AttirraNotice.snackBar(
                      _signup
                          ? AttirraNoticeType.welcome
                          : AttirraNoticeType.success,
                      _signup
                          ? '🎉 Your profile preview is ready, $name.'
                          : 'Welcome back, $name.',
                    ),
                  );
                },
                child: Text(_signup ? 'Create profile' : 'Sign in'),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed: () => setState(() => _signup = !_signup),
                child: Text(
                  _signup
                      ? 'Already have a profile? Sign in'
                      : 'New to Attirra? Create a profile',
                ),
              ),
            ),
            if (!_signup)
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  key: const ValueKey('forgot-password'),
                  onPressed: () => AttirraNotice.show(
                    context,
                    AttirraNoticeType.information,
                    'Password reset is unavailable until a Firebase authentication service is configured.',
                  ),
                  child: const Text('Forgot password?'),
                ),
              ),
            const Text(
              'Preview only: this device-only profile does not authenticate your identity or protect private data.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedInk, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({
    required this.name,
    required this.email,
    required this.onSaveProfile,
    required this.onInfo,
    required this.onTab,
    required this.styleProfile,
  });
  final String name;
  final String email;
  final void Function(String, String) onSaveProfile;
  final ValueChanged<String> onInfo;
  final ValueChanged<int> onTab;
  final Map<String, String> styleProfile;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
      children: [
        const _SectionHeading(
          eyebrow: 'YOUR LITTLE CORNER',
          title: 'The celebration is yours',
          subtitle: 'Your profile and your inspiration, together in one place.',
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFECE5DC)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 29,
                backgroundColor: Color(0xFFF1E5DF),
                child: Icon(Icons.person_outline, color: wine, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 22,
                      ),
                    ),
                    Text(
                      email,
                      style: const TextStyle(color: mutedInk, fontSize: 13),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () async {
                  final signOut = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Sign out of this device?'),
                      content: const Text(
                        'Your local saved inspiration will stay on this device.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Stay signed in'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Sign out'),
                        ),
                      ],
                    ),
                  );
                  if (signOut == true) onSaveProfile('', '');
                },
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _MoreLink(
          title: 'Wishlist & saved designs',
          description: 'All the looks you have kept close.',
          icon: Icons.favorite_border,
          onTap: () => onTab(4),
        ),
        _MoreLink(
          title: 'Wedding checklist',
          description: 'Every finishing touch, one step at a time.',
          icon: Icons.task_alt,
          onTap: () => onTab(2),
        ),
        _MoreLink(
          title: 'Contact & feedback',
          description: 'Let’s make your Attirra experience lovelier.',
          icon: Icons.chat_bubble_outline,
          onTap: () => onInfo('Contact'),
        ),
        _MoreLink(
          title: 'ATTIRRA Style DNA',
          description:
              '${styleProfile['tradition']} · ${styleProfile['style']} · ${styleProfile['colour']}',
          icon: Icons.auto_awesome_outlined,
          onTap: () => onInfo('Style DNA'),
        ),
        _MoreLink(
          title: 'Cultural intelligence studio',
          description: 'Regional inspiration and cultural context.',
          icon: Icons.temple_hindu_outlined,
          onTap: () => onInfo('Cultural studio'),
        ),
        _MoreLink(
          title: 'Wedding look composer',
          description: 'Build a coordinated look and view its score.',
          icon: Icons.design_services_outlined,
          onTap: () => onInfo('Look composer'),
        ),
        _MoreLink(
          title: 'All wedding studios',
          description:
              'Explore the complete set of additional wedding studios.',
          icon: Icons.dashboard_customize_outlined,
          onTap: () => onInfo('Studio collection'),
        ),
        const SizedBox(height: 15),
        const Text(
          'Profile details are stored locally on this device. No account data is sent to a server.',
          style: TextStyle(color: mutedInk, fontSize: 11),
        ),
      ],
    );
  }
}

class _MoreLink extends StatelessWidget {
  const _MoreLink({
    required this.title,
    required this.description,
    required this.icon,
    this.onTap,
  });
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: Color(0xFFECE5DC)),
    ),
    child: ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFF4ECE8),
        child: Icon(icon, color: wine, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        description,
        style: const TextStyle(color: mutedInk, fontSize: 12),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
    ),
  );
}

class _GalleryPage extends StatelessWidget {
  const _GalleryPage({required this.onInfo});
  final ValueChanged<String> onInfo;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
      children: [
        const _SectionHeading(
          eyebrow: 'THE MOODBOARD',
          title: 'A little wedding day daydream',
          subtitle: 'Gather colours, textures and moments to make the celebration your own.',
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 900
                ? 3
                : constraints.maxWidth > 550
                ? 2
                : 1;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: galleryItems.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: .86,
              ),
              itemBuilder: (context, index) {
                final item = galleryItems[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _CoverImage(url: item.$2, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.center,
                            colors: [
                              Colors.black.withValues(alpha: .68),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        bottom: 15,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'Georgia',
                                fontSize: 19,
                              ),
                            ),
                            Text(
                              item.$3,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => onInfo('Contact'),
          icon: const Icon(Icons.mail_outline),
          label: const Text('Share your inspiration with us'),
        ),
      ],
    );
  }
}

class _StoryPage extends StatelessWidget {
  const _StoryPage({required this.onInfo});
  final ValueChanged<String> onInfo;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
    children: [
      const _SectionHeading(
        eyebrow: 'A NOTE FROM ATTIRRA',
        title: 'Indian wedding style, made personal.',
        subtitle: 'A place to explore, imagine and bring the many moments of a wedding together.',
      ),
      const SizedBox(height: 25),
      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 300,
          child: const _CoverImage(
            url: 'https://images.unsplash.com/photo-1519741497674-611481863552?auto=format&fit=crop&w=1400&q=80',
            fit: BoxFit.cover,
          ),
        ),
      ),
      const SizedBox(height: 25),
      const Text(
        'Every wedding is a collection of stories.',
        style: TextStyle(fontFamily: 'Georgia', fontSize: 26),
      ),
      const SizedBox(height: 10),
      const Text(
        'The excitement of the first invitation. The colour of a mehendi afternoon. The joyful blur of a sangeet, and the quiet magic of the wedding day itself. Attirra brings inspiration for each of those moments into one thoughtful wardrobe.',
        style: TextStyle(color: mutedInk, fontSize: 15, height: 1.8),
      ),
      const SizedBox(height: 12),
      const Text(
        'We believe getting dressed can be part of the celebration: expressive, rooted in tradition, open to modern style, and always yours. Find a look, play with a palette, coordinate with your people and save the ideas you love.',
        style: TextStyle(color: mutedInk, fontSize: 15, height: 1.8),
      ),
      const SizedBox(height: 22),
      FilledButton(
        onPressed: () => onInfo('Gallery'),
        child: const Text('Explore the inspiration gallery'),
      ),
    ],
  );
}

class _ContactPage extends StatefulWidget {
  const _ContactPage();

  @override
  State<_ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<_ContactPage> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
    children: [
      const _SectionHeading(
        eyebrow: 'WE’RE LISTENING',
        title: 'Write us a little note',
        subtitle: 'Questions, feedback or a wedding-style daydream — there’s room for all of it.',
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFECE5DC)),
        ),
        child: Form(
          key: _key,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Your name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please add your name.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    value == null ||
                        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(value.trim())
                    ? 'Enter a valid email address.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _message,
                minLines: 4,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Your message',
                  alignLabelWithHint: true,
                ),
                validator: (value) => value == null || value.trim().length < 10
                    ? 'Please share a little more (at least 10 characters).'
                    : null,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    if (!_key.currentState!.validate()) return;
                    AttirraNotice.show(
                      context,
                      AttirraNoticeType.information,
                      'Thank you for your note. This preview does not send messages to a server.',
                    );
                    _message.clear();
                  },
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Send your note'),
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'This form is a local preview; messages are not transmitted.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedInk, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFECE5DC)),
    ),
    child: Column(
      children: [
        Icon(icon, color: wine, size: 30),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(fontFamily: 'Georgia', fontSize: 19),
        ),
        const SizedBox(height: 5),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: mutedInk, fontSize: 12),
        ),
      ],
    ),
  );
}

class _CoverImage extends StatelessWidget {
  const _CoverImage({
    required this.url,
    required this.fit,
    this.alignment = Alignment.center,
  });
  final String url;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image.network(
    url,
    fit: fit,
    alignment: alignment,
    errorBuilder: (context, error, stackTrace) => Container(
      color: const Color(0xFFE9DDD1),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Color(0xFF9B8879),
          size: 30,
        ),
      ),
    ),
    loadingBuilder: (context, child, progress) => progress == null
        ? child
        : Container(
            color: const Color(0xFFF0E9E1),
            alignment: Alignment.center,
            child: const Icon(Icons.auto_awesome, color: Color(0xFFBBA891)),
          ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .92),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: wine,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: .5,
      ),
    ),
  );
}

class _PaletteDot extends StatelessWidget {
  const _PaletteDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
    ),
  );
}

class Outfit {
  const Outfit({
    required this.id,
    required this.name,
    required this.category,
    required this.occasion,
    required this.colour,
    required this.style,
    required this.image,
    required this.tag,
    required this.accessory,
    this.culturalRegions = const [],
  });

  final String id;
  final String name;
  final String category;
  final String occasion;
  final String colour;
  final String style;
  final String image;
  final String tag;
  final String accessory;
  final List<String> culturalRegions;
}

class CulturalGuide {
  const CulturalGuide({
    required this.region,
    required this.description,
    required this.attire,
    required this.adornment,
    required this.note,
    required this.icon,
  });

  final String region;
  final String description;
  final String attire;
  final String adornment;
  final String note;
  final IconData icon;
}

class OccasionPlan {
  const OccasionPlan(this.name, this.note, this.icon, this.tint, this.accent);
  final String name;
  final String note;
  final IconData icon;
  final Color tint;
  final Color accent;
}

class Palette {
  const Palette(this.name, this.mood, this.description, this.colours);
  final String name;
  final String mood;
  final String description;
  final List<(String, Color)> colours;
}

const styleDnaDefaults = <String, String>{
  'tradition': 'Not sure yet',
  'region': 'Not sure yet',
  'occasion': 'Wedding',
  'style': 'Traditional',
  'colour': 'Rose',
  'jewellery': 'Polki / kundan',
};

const styleDnaOptions = <String, List<String>>{
  'tradition': [
    'Tamil',
    'Kerala',
    'Telugu',
    'Kannada',
    'Pan-Indian / mixed',
    'Not sure yet',
  ],
  'region': [
    'South India',
    'North India',
    'East India',
    'West India',
    'Diaspora / blended',
    'Not sure yet',
  ],
  'occasion': ['Engagement', 'Mehendi', 'Haldi', 'Wedding', 'Reception'],
  'style': ['Traditional', 'Modern', 'Vintage', 'Fusion'],
  'colour': ['Rose', 'Ivory', 'Emerald', 'Ruby', 'Gold', 'Blush'],
  'jewellery': [
    'Polki / kundan',
    'Temple / antique gold',
    'Pearls',
    'Minimal / contemporary',
  ],
};

const garmentOptions = [
  'Saree',
  'Lehenga',
  'Pavadai dhavani',
  'Salwar suit',
  'Kurta',
  'Sherwani',
  'Blouse styling',
];

const culturalGuides = [
  CulturalGuide(
    region: 'Tamil Nadu',
    description: 'Kanchipuram silk is a well-known wedding textile inspiration; attire differs across Tamil communities and ceremonies.',
    attire: 'Kanchipuram or other silk sarees; veshti with angavastram are options in some wedding settings.',
    adornment: 'Temple-style jewellery is one possible direction, not a universal requirement.',
    note: 'Ask which ceremony and family tradition the look is for before choosing motifs or jewellery.',
    icon: Icons.temple_hindu_outlined,
  ),
  CulturalGuide(
    region: 'Kerala',
    description: 'Kasavu textiles are a recognisable Kerala styling reference, while wedding attire varies considerably by community and faith.',
    attire: 'Settu saree or kasavu-inspired draping for some celebrations; other regional and community styles are also common.',
    adornment: 'Gold jewellery and fresh flowers can be inspiration; neither is prescribed for every person or ceremony.',
    note: 'Confirm the event’s customs and the couple’s preferences rather than assuming one Kerala wedding style.',
    icon: Icons.local_florist_outlined,
  ),
  CulturalGuide(
    region: 'Telugu traditions',
    description: 'Telugu wedding customs span many regions, families, and communities; attire choices reflect that diversity.',
    attire: 'Silk sarees and pancha with kanduva are examples seen in some ceremonies, with many other choices.',
    adornment: 'Traditional gold or temple-inspired pieces may complement a chosen look when they fit the family’s custom.',
    note: 'Use the specific ceremony and family guidance as the reference for styling.',
    icon: Icons.auto_awesome_outlined,
  ),
  CulturalGuide(
    region: 'Karnataka',
    description: 'Karnataka includes distinct regional traditions; Mysore silk and Ilkal textiles are two possible wardrobe references.',
    attire: 'Mysore silk or Ilkal sarees, and panche or dhoti with angavastra, may inspire some looks.',
    adornment: 'Choose jewellery and motifs with the wearer and family; styles differ across Karnataka communities.',
    note: 'Kodava, coastal, North Karnataka, and other traditions should not be collapsed into one look.',
    icon: Icons.diamond_outlined,
  ),
];

const outfits = [
  Outfit(
    id: 'rose-bridal',
    name: 'The Rose Heirloom',
    category: 'Bridal',
    occasion: 'Wedding',
    colour: 'Rose',
    style: 'Heirloom embroidery',
    image: 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=850&q=82',
    tag: 'THE BRIDAL EDIT',
    accessory: 'kundan haar and a soft rose potli',
  ),
  Outfit(
    id: 'ivory-sherwani',
    name: 'Ivory in Bloom',
    category: 'Groom',
    occasion: 'Wedding',
    colour: 'Ivory',
    style: 'Modern regal',
    image: 'https://images.unsplash.com/photo-1593030761757-71fae45fa0e7?auto=format&fit=crop&w=850&q=82',
    tag: 'GROOM FAVOURITE',
    accessory: 'a pearl mala and embroidered juttis',
  ),
  Outfit(
    id: 'emerald-mehendi',
    name: 'Garden Afterglow',
    category: 'Guest',
    occasion: 'Mehendi',
    colour: 'Emerald',
    style: 'Contemporary',
    image: 'https://images.unsplash.com/photo-1583391733956-6c78276477e7?auto=format&fit=crop&w=850&q=82',
    tag: 'MEHENDI MOMENT',
    accessory: 'gold jhumkas and floral hair pins',
  ),
  Outfit(
    id: 'ruby-sangeet',
    name: 'Ruby Raaga',
    category: 'Bridal',
    occasion: 'Sangeet',
    colour: 'Ruby',
    style: 'Celebration',
    image: 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?auto=format&fit=crop&w=850&q=82',
    tag: 'DANCE FLOOR READY',
    accessory: 'a statement choker and delicate heels',
  ),
  Outfit(
    id: 'gold-family',
    name: 'Sunlit Zari',
    category: 'Family',
    occasion: 'Reception',
    colour: 'Gold',
    style: 'Classic',
    image: 'https://images.unsplash.com/photo-1599643478518-a784e5dc4c8f?auto=format&fit=crop&w=850&q=82',
    tag: 'FAMILY EDIT',
    accessory: 'antique gold bangles and a potli',
  ),
  Outfit(
    id: 'blush-guest',
    name: 'Petal & Pearl',
    category: 'Guest',
    occasion: 'Sangeet',
    colour: 'Rose',
    style: 'Soft contemporary',
    image: 'https://images.unsplash.com/photo-1617627143750-d86bc21e42bb?auto=format&fit=crop&w=850&q=82',
    tag: 'GUEST FAVOURITE',
    accessory: 'pearl drops and embroidered heels',
  ),
  Outfit(
    id: 'ivory-reception',
    name: 'Moonlit Mogra',
    category: 'Bridal',
    occasion: 'Reception',
    colour: 'Ivory',
    style: 'Modern heirloom',
    image: 'https://images.unsplash.com/photo-1519741497674-611481863552?auto=format&fit=crop&w=850&q=82',
    tag: 'THE RECEPTION EDIT',
    accessory: 'diamond polki and a sleek clutch',
  ),
  Outfit(
    id: 'emerald-groom',
    name: 'The Emerald Baraat',
    category: 'Groom',
    occasion: 'Sangeet',
    colour: 'Emerald',
    style: 'Regal',
    image: 'https://images.unsplash.com/photo-1590736969955-71cc94901144?auto=format&fit=crop&w=850&q=82',
    tag: 'GROOM EDIT',
    accessory: 'a layered pearl mala and mojaris',
  ),
  Outfit(
    id: 'gold-family-edit',
    name: 'Champagne Gathering',
    category: 'Family',
    occasion: 'Wedding',
    colour: 'Gold',
    style: 'Festive',
    image: 'https://images.unsplash.com/photo-1583391733981-849840c7c795?auto=format&fit=crop&w=850&q=82',
    tag: 'FAMILY FAVOURITE',
    accessory: 'kundan studs and embroidered juttis',
  ),
  Outfit(
    id: 'ruby-guest',
    name: 'Gulabi Shaam',
    category: 'Guest',
    occasion: 'Reception',
    colour: 'Ruby',
    style: 'Classic',
    image: 'https://images.unsplash.com/photo-1610030469668-8e9f641aafc9?auto=format&fit=crop&w=850&q=82',
    tag: 'EVENING EDIT',
    accessory: 'a delicate maang tikka and potli',
  ),
];

const occasionCards = [
  ('Mehendi', Color(0xFFE7EEE2), Icons.spa_outlined, Color(0xFF567352)),
  ('Sangeet', Color(0xFFF1E6E7), Icons.music_note, Color(0xFF9C5862)),
  ('Wedding', Color(0xFFF2E9DA), Icons.favorite_border, Color(0xFF9D7941)),
  (
    'Reception',
    Color(0xFFE6E9EE),
    Icons.nightlight_outlined,
    Color(0xFF56677F),
  ),
  ('Family', Color(0xFFF0E7DE), Icons.groups_outlined, Color(0xFF8A634A)),
];

const occasionPlans = [
  OccasionPlan(
    'Mehendi',
    'Joyful colour, easy movement and playful details.',
    Icons.spa_outlined,
    Color(0xFFE7EEE2),
    Color(0xFF567352),
  ),
  OccasionPlan(
    'Sangeet',
    'A little shimmer, made for the dance floor.',
    Icons.music_note,
    Color(0xFFF1E6E7),
    Color(0xFF9C5862),
  ),
  OccasionPlan(
    'Wedding ceremony',
    'Timeless heirlooms and meaningful accents.',
    Icons.favorite_border,
    Color(0xFFF2E9DA),
    Color(0xFF9D7941),
  ),
  OccasionPlan(
    'Reception',
    'An elegant final look with just enough drama.',
    Icons.nightlight_outlined,
    Color(0xFFE6E9EE),
    Color(0xFF56677F),
  ),
  OccasionPlan(
    'Family gathering',
    'Coordinate beautifully, without matching exactly.',
    Icons.groups_outlined,
    Color(0xFFF0E7DE),
    Color(0xFF8A634A),
  ),
];

const checklistItems = [
  'Choose and tailor ceremony and reception outfits',
  'Plan distinct looks for mehendi, haldi and sangeet',
  'Select jewellery, heirlooms and occasion accessories',
  'Confirm footwear, comfort and final fitting',
  'Organize family gifts and wedding essentials',
  'Schedule beauty trials and finish final packing',
];

const palettes = [
  Palette(
    '01 · The rose garden',
    'Romantic, rooted and radiant',
    'A warm rose centre with antique gold and soft ivory for a timeless celebration.',
    [
      ('Rose', Color(0xFF9A454D)),
      ('Antique gold', Color(0xFFC19A5A)),
      ('Mogra ivory', Color(0xFFF0E8D9)),
      ('Sage', Color(0xFF87917B)),
      ('Henna', Color(0xFF5C493E)),
    ],
  ),
  Palette(
    '02 · The marigold hour',
    'Sunlit, joyful and full of life',
    'Marigold and terracotta meet fresh greens for a vivid daytime celebration.',
    [
      ('Marigold', Color(0xFFD09232)),
      ('Terracotta', Color(0xFFB7654F)),
      ('Leaf', Color(0xFF667E5F)),
      ('Sand', Color(0xFFE8D3AE)),
      ('Cream', Color(0xFFF4EADB)),
    ],
  ),
  Palette(
    '03 · The midnight mehfil',
    'Deep, luminous and a little dramatic',
    'Emerald and plum find their glow in warm champagne and soft blush.',
    [
      ('Emerald', Color(0xFF3B6250)),
      ('Plum', Color(0xFF6D3D59)),
      ('Champagne', Color(0xFFD8BE91)),
      ('Blush', Color(0xFFDCA7A1)),
      ('Midnight', Color(0xFF343E49)),
    ],
  ),
  Palette(
    '04 · The ivory affair',
    'Quietly elegant with a modern edge',
    'Pearl, dusty rose and muted olive make a graceful palette that feels effortless.',
    [
      ('Pearl', Color(0xFFEFE8DB)),
      ('Dusty rose', Color(0xFFC18783)),
      ('Olive', Color(0xFF82836A)),
      ('Mauve', Color(0xFF998494)),
      ('Warm taupe', Color(0xFF9A8072)),
    ],
  ),
];

const galleryItems = [
  (
    'Ritual & rose',
    'https://images.unsplash.com/photo-1519741497674-611481863552?auto=format&fit=crop&w=900&q=80',
    'A ceremony in warm light',
  ),
  (
    'An evening in gold',
    'https://images.unsplash.com/photo-1599643478518-a784e5dc4c8f?auto=format&fit=crop&w=900&q=80',
    'A little heirloom sparkle',
  ),
  (
    'The modern muse',
    'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=900&q=80',
    'Tradition, in a new light',
  ),
  (
    'Garden gathering',
    'https://images.unsplash.com/photo-1583391733956-6c78276477e7?auto=format&fit=crop&w=900&q=80',
    'Fresh colour for day celebrations',
  ),
  (
    'A joyful baraat',
    'https://images.unsplash.com/photo-1593030761757-71fae45fa0e7?auto=format&fit=crop&w=900&q=80',
    'The groom edit, reimagined',
  ),
  (
    'Petals & pearls',
    'https://images.unsplash.com/photo-1617627143750-d86bc21e42bb?auto=format&fit=crop&w=900&q=80',
    'Details that make it yours',
  ),
];
