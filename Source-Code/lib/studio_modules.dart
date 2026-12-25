import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

const studioModules = <StudioModule>[
  StudioModule(
    'My digital wardrobe',
    Icons.checkroom_outlined,
    'Bring pieces you already own into the planning conversation.',
    [
      'Saree',
      'Lehenga',
      'Pavadai dhavani',
      'Salwar suit',
      'Kurta',
      'Sherwani',
      'Blouse',
    ],
  ),
  StudioModule(
    'Jewellery treasure box',
    Icons.diamond_outlined,
    'Collect a jewellery direction and pair it with an outfit.',
    [
      'Necklace',
      'Earrings',
      'Bangles',
      'Vanki',
      'Maang tikka',
      'Temple jewellery',
    ],
  ),
  StudioModule(
    'Hairstyle & beauty studio',
    Icons.spa_outlined,
    'Save a hair and beauty mood for each celebration.',
    [
      'Jasmine braid',
      'Soft waves',
      'Classic bun',
      'Floral updo',
      'Fresh, minimal makeup',
      'Defined evening look',
    ],
  ),
  StudioModule(
    'Wedding invitation designer',
    Icons.mail_outline,
    'Draft a coordinated invitation preview for your celebration.',
    [
      'Botanical',
      'Classic gold',
      'Ivory minimal',
      'Regional motif inspiration',
    ],
  ),
  StudioModule(
    'Bridal shopping checklist',
    Icons.checklist_outlined,
    'Continue in the existing planner checklist, expanded for bridal shopping.',
    [],
    destination: 'Planner',
  ),
  StudioModule(
    'Fabric & weave explorer',
    Icons.texture_outlined,
    'Explore textile references before choosing a garment.',
    [
      'Kanchipuram silk',
      'Banarasi',
      'Mysore silk',
      'Ilkal',
      'Organza',
      'Cotton',
      'Zari',
      'Embroidery',
    ],
  ),
  StudioModule(
    'Wedding theme designer',
    Icons.palette_outlined,
    'Bring attire colours, flowers and celebration details into one theme.',
    ['Stage', 'Flowers', 'Mandap', 'Invitation', 'Lighting', 'Table details'],
  ),
  StudioModule(
    'Heritage collection',
    Icons.temple_hindu_outlined,
    'Continue to the existing regional culture inspiration guides.',
    [],
    destination: 'Cultural studio',
  ),
  StudioModule(
    'Saree draping studio',
    Icons.auto_awesome_outlined,
    'Collect draping references and questions for a trusted draper.',
    [
      'Nivi-inspired',
      'Madisar reference',
      'Settu drape reference',
      'Ilkal drape reference',
      'Ask my draper',
    ],
  ),
  StudioModule(
    'Mehendi design studio',
    Icons.draw_outlined,
    'Save a henna inspiration direction for your artist consultation.',
    [
      'Fine-line florals',
      'Paisley details',
      'Geometric accents',
      'Botanical palms',
      'Traditional motifs',
    ],
  ),
  StudioModule(
    'Floral styling studio',
    Icons.local_florist_outlined,
    'Coordinate hair flowers, bouquets and celebration florals.',
    [
      'Jasmine',
      'Marigold',
      'Rose',
      'Orchid',
      'Seasonal local flowers',
      'Greenery',
    ],
  ),
  StudioModule(
    'Wedding gift studio',
    Icons.card_giftcard_outlined,
    'Collect thoughtful gift ideas and personalisation notes.',
    [
      'Welcome gift',
      'Family keepsake',
      'Guest favour',
      'Handcrafted textile',
      'Personal note',
    ],
  ),
  StudioModule(
    'Style makeover lab',
    Icons.compare_outlined,
    'Compare two complete catalogue looks side by side.',
    ['Compare looks'],
    compareLooks: true,
  ),
  StudioModule(
    'Family heritage vault',
    Icons.family_restroom_outlined,
    'Keep an heirloom note and its story in your local style vault.',
    [
      'Family saree',
      'Inherited jewellery',
      'Wedding keepsake',
      'A story to remember',
    ],
  ),
  StudioModule(
    'Mandap & stage designer',
    Icons.church_outlined,
    'Explore stage, mandap and attire colours as one visual direction.',
    [
      'Ivory and foliage',
      'Marigold garden',
      'Rose and soft gold',
      'Midnight and jasmine',
      'Family-inspired colours',
    ],
  ),
  StudioModule(
    'Wedding moodboard',
    Icons.photo_library_outlined,
    'Continue to the existing inspiration gallery and moodboard.',
    [],
    destination: 'Gallery',
  ),
];

enum AttirraNoticeType {
  welcome,
  success,
  information,
  reminder,
  warning,
  error,
  empty,
}

class AttirraNotice {
  const AttirraNotice._();

  static void show(
    BuildContext context,
    AttirraNoticeType type,
    String message,
  ) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      throw StateError('The Attirra notification host is not available.');
    }
    messenger.showSnackBar(snackBar(type, message));
  }

  static SnackBar snackBar(AttirraNoticeType type, String message) {
    final presentation = _noticePresentations[type]!;
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: presentation.$2,
      content: Row(
        children: [
          Text(presentation.$1, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 11),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

class StickerBadge extends StatelessWidget {
  const StickerBadge({required this.sticker, required this.label, super.key});

  final String sticker;
  final String label;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduceMotion ? 1 : .9, end: 1),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Semantics(
        label: label,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .75),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(sticker, style: const TextStyle(fontSize: 17)),
        ),
      ),
    );
  }
}

const _noticePresentations = <AttirraNoticeType, (String, Color)>{
  AttirraNoticeType.welcome: ('👑', Color(0xFF594267)),
  AttirraNoticeType.success: ('✨', Color(0xFF49644F)),
  AttirraNoticeType.information: ('💍', Color(0xFF465A71)),
  AttirraNoticeType.reminder: ('🌸', Color(0xFF805C62)),
  AttirraNoticeType.warning: ('🧵', Color(0xFF8A6633)),
  AttirraNoticeType.error: ('🪷', Color(0xFF8B4146)),
  AttirraNoticeType.empty: ('💜', Color(0xFF655070)),
};

class StudioModule {
  const StudioModule(
    this.title,
    this.icon,
    this.description,
    this.ideas, {
    this.destination,
    this.compareLooks = false,
  });

  final String title;
  final IconData icon;
  final String description;
  final List<String> ideas;
  final String? destination;
  final bool compareLooks;
}

class _StickerCollection extends StatelessWidget {
  const _StickerCollection();

  static const stickers = [
    ('👑', 'Welcome'),
    ('💜', 'Saved'),
    ('✨', 'Look'),
    ('💍', 'Jewellery'),
    ('🌸', 'Events'),
    ('🎨', 'Palette'),
    ('🪷', 'Culture'),
    ('🎉', 'Profile'),
    ('🧵', 'Style'),
  ];

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 7,
    runSpacing: 7,
    children: stickers
        .map(
          (item) => StickerBadge(
            sticker: item.$1,
            label: 'ATTIRRA ${item.$2} sticker',
          ),
        )
        .toList(),
  );
}

class StudioHubPage extends StatelessWidget {
  const StudioHubPage({
    required this.onOpen,
    required this.savedCount,
    super.key,
  });

  final ValueChanged<StudioModule> onOpen;
  final int savedCount;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
    children: [
      const _StudioHeading(
        eyebrow: 'THE ATTIRRA STUDIO COLLECTION',
        title: 'Many ways to make it yours',
        subtitle: 'Explore your wardrobe, traditions and celebration details in one connected creative space.',
      ),
      const SizedBox(height: 17),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF2E9E1),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            const StickerBadge(sticker: '✨', label: 'Saved inspiration'),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                '$savedCount ideas in your local style vault',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const _StickerCollection(),
      const SizedBox(height: 18),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 1000
              ? 3
              : constraints.maxWidth > 600
              ? 2
              : 1;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: studioModules.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: columns == 1 ? 2.4 : 1.6,
            ),
            itemBuilder: (context, index) {
              final module = studioModules[index];
              return InkWell(
                onTap: () => onOpen(module),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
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
                            backgroundColor: const Color(0xFFF3ECE5),
                            child: Icon(
                              module.icon,
                              color: const Color(0xFF7F3345),
                            ),
                          ),
                          const Spacer(),
                          if (module.destination != null)
                            const Text(
                              'OPEN',
                              style: TextStyle(
                                color: Color(0xFF9B794F),
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w700,
                                fontSize: 9,
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        module.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        module.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF817972),
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    ],
  );
}

class StudioDetailPage extends StatefulWidget {
  const StudioDetailPage({
    required this.module,
    required this.lookNames,
    required this.paletteNames,
    required this.onSave,
    required this.onOpenExisting,
    super.key,
  });

  final StudioModule module;
  final List<String> lookNames;
  final List<String> paletteNames;
  final ValueChanged<Map<String, String>> onSave;
  final ValueChanged<String> onOpenExisting;

  @override
  State<StudioDetailPage> createState() => _StudioDetailPageState();
}

class _StudioDetailPageState extends State<StudioDetailPage> {
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();
  final _venueController = TextEditingController();
  final _noteController = TextEditingController();
  late String _selectedIdea = widget.module.ideas.first;
  late String _firstLook = widget.lookNames.first;
  late String _secondLook = widget.lookNames.length > 1
      ? widget.lookNames[1]
      : widget.lookNames.first;
  late String _palette = widget.paletteNames.first;

  bool get _isInvitation =>
      widget.module.title == 'Wedding invitation designer';
  bool get _isDigitalWardrobe => widget.module.title == 'My digital wardrobe';
  bool get _isJewellery => widget.module.title == 'Jewellery treasure box';
  bool get _isHeritageVault => widget.module.title == 'Family heritage vault';

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _venueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _imageFor(String name) => studioLookImages[name] ?? '';

  void _saveIdea() {
    widget.onSave({
      'studio': widget.module.title,
      'outfit': _isHeritageVault && _nameController.text.trim().isNotEmpty
          ? _nameController.text.trim()
          : _isInvitation
          ? (_nameController.text.trim().isEmpty
                ? 'Wedding invitation draft'
                : 'Invitation · ${_nameController.text.trim()}')
          : _selectedIdea,
      'image': _isHeritageVault ? '' : _imageFor(_firstLook),
      'colour': _palette,
      'style': widget.module.title,
      'note': _noteController.text.trim(),
      'occasion': _dateController.text.trim(),
      'venue': _venueController.text.trim(),
      'companion': _isInvitation ? _venueController.text.trim() : _secondLook,
      'garment': _isDigitalWardrobe ? _selectedIdea : '',
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.module.destination != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onOpenExisting(widget.module.destination!);
      });
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 42),
      children: [
        _StudioHeading(
          eyebrow: 'ATTIRRA · ${widget.module.title.toUpperCase()}',
          title: widget.module.title,
          subtitle: widget.module.description,
        ),
        const SizedBox(height: 20),
        if (_isInvitation) _buildInvitationForm(),
        if (widget.module.compareLooks) _buildCompare(),
        if (!_isInvitation && !widget.module.compareLooks) _buildStudioEditor(),
        const SizedBox(height: 14),
        FilledButton.icon(
          key: const ValueKey('studio-save'),
          onPressed: _isInvitation ? _showInvitationPreview : _saveIdea,
          icon: Icon(
            _isInvitation
                ? Icons.visibility_outlined
                : Icons.bookmark_add_outlined,
          ),
          label: Text(
            _isInvitation ? 'Preview invitation' : 'Save to my style vault',
          ),
        ),
        if (_isInvitation) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _saveIdea,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save invitation draft'),
          ),
        ],
        const SizedBox(height: 10),
        Text(
          _isInvitation
              ? 'Invitation drafts are stored only on this device. Use browser print for printing or Save as PDF.'
              : 'Your selection is a locally saved inspiration note, not a purchase, a tradition rule, or a professional fitting recommendation.',
          style: const TextStyle(
            color: Color(0xFF817972),
            fontSize: 11,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildStudioEditor() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFECE5DC)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StudioDropdown(
          label: _isDigitalWardrobe
              ? 'What are you planning with?'
              : _isJewellery
              ? 'Jewellery piece'
              : 'Inspiration direction',
          value: _selectedIdea,
          options: widget.module.ideas,
          onChanged: (value) => setState(() => _selectedIdea = value),
        ),
        if (!_isJewellery &&
            !_isHeritageVault &&
            widget.lookNames.isNotEmpty) ...[
          const SizedBox(height: 12),
          _StudioDropdown(
            label: _isDigitalWardrobe ? 'Wardrobe item' : 'Outfit inspiration',
            value: _firstLook,
            options: widget.lookNames,
            onChanged: (value) => setState(() => _firstLook = value),
          ),
        ],
        const SizedBox(height: 12),
        _StudioDropdown(
          label: _isJewellery
              ? 'Metal / colour direction'
              : 'Celebration colour palette',
          value: _palette,
          options: widget.paletteNames,
          onChanged: (value) => setState(() => _palette = value),
        ),
        if (widget.module.compareLooks ||
            widget.module.title == 'Style makeover lab') ...[
          const SizedBox(height: 12),
          _StudioDropdown(
            label: 'Compare with',
            value: _secondLook,
            options: widget.lookNames
                .where((name) => name != _firstLook)
                .toList(),
            onChanged: (value) => setState(() => _secondLook = value),
          ),
        ],
        if (_isHeritageVault) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Heirloom name'),
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _noteController,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: _isHeritageVault
                ? 'A family story or care note'
                : 'Personal notes (optional)',
            alignLabelWithHint: true,
          ),
        ),
        if (_firstLook.isNotEmpty && !_isHeritageVault) ...[
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 210,
              child: _imageFor(_firstLook).isEmpty
                  ? const ColoredBox(
                      color: Color(0xFFF2E9E1),
                      child: Center(child: Icon(Icons.auto_awesome_outlined)),
                    )
                  : Image.network(
                      _imageFor(_firstLook),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: Color(0xFFF2E9E1),
                        child: Center(child: Icon(Icons.broken_image_outlined)),
                      ),
                    ),
            ),
          ),
        ],
        if (widget.module.compareLooks) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _LookCompareTile(
                  label: _firstLook,
                  image: _imageFor(_firstLook),
                  palette: _palette,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _LookCompareTile(
                  label: _secondLook,
                  image: _imageFor(_secondLook),
                  palette: _palette,
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );

  Widget _buildCompare() => _buildStudioEditor();

  Widget _buildInvitationForm() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFECE5DC)),
    ),
    child: Column(
      children: [
        TextField(
          controller: _nameController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Couple names'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _dateController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Wedding date'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _venueController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Venue'),
        ),
        const SizedBox(height: 12),
        _StudioDropdown(
          label: 'Invitation design direction',
          value: _selectedIdea,
          options: widget.module.ideas,
          onChanged: (value) => setState(() => _selectedIdea = value),
        ),
        const SizedBox(height: 12),
        _StudioDropdown(
          label: 'Colour theme',
          value: _palette,
          options: widget.paletteNames,
          onChanged: (value) => setState(() => _palette = value),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF3ECE5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              const Text(
                'YOU ARE INVITED',
                style: TextStyle(
                  letterSpacing: 2,
                  color: Color(0xFF7F3345),
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _nameController.text.trim().isEmpty
                    ? 'Your names here'
                    : _nameController.text.trim(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Georgia', fontSize: 22),
              ),
              const SizedBox(height: 5),
              Text(
                [_dateController.text.trim(), _venueController.text.trim()]
                    .where((value) => value.isNotEmpty)
                    .join(' · ')
                    .ifEmpty('Wedding date · Venue'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF817972), fontSize: 12),
              ),
              const SizedBox(height: 9),
              Text(
                '${_selectedIdea.toUpperCase()} · ${_palette.toUpperCase()}',
                style: const TextStyle(
                  color: Color(0xFF9B794F),
                  letterSpacing: 1,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  void _showInvitationPreview() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Invitation preview'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(_invitationText),
            const SizedBox(height: 12),
            const Text(
              'Copy the draft, or use your browser print command to print this preview / save as PDF.',
              style: TextStyle(color: Color(0xFF817972), fontSize: 11),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _invitationText));
              if (!context.mounted) return;
              AttirraNotice.show(
                context,
                AttirraNoticeType.success,
                'Invitation text copied. Use browser print to print or save as PDF.',
              );
              Navigator.pop(context);
            },
            child: const Text('Copy invitation'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String get _invitationText => [
    'You are invited',
    _nameController.text.trim(),
    _dateController.text.trim(),
    _venueController.text.trim(),
    _selectedIdea,
    _palette,
  ].where((value) => value.isNotEmpty).join('\n');
}

class _StudioDropdown extends StatelessWidget {
  const _StudioDropdown({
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

class _LookCompareTile extends StatelessWidget {
  const _LookCompareTile({
    required this.label,
    required this.image,
    required this.palette,
  });

  final String label;
  final String image;
  final String palette;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: SizedBox(
          height: 145,
          width: double.infinity,
          child: image.isEmpty
              ? const ColoredBox(
                  color: Color(0xFFF2E9E1),
                  child: Center(child: Icon(Icons.image_outlined)),
                )
              : Image.network(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: Color(0xFFF2E9E1),
                    child: Center(child: Icon(Icons.broken_image_outlined)),
                  ),
                ),
        ),
      ),
      const SizedBox(height: 6),
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
      ),
      Text(
        palette,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Color(0xFF817972), fontSize: 9),
      ),
    ],
  );
}

class _StudioHeading extends StatelessWidget {
  const _StudioHeading({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });
  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow,
        style: const TextStyle(
          color: Color(0xFFB88A4A),
          letterSpacing: 1.8,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        title,
        style: const TextStyle(
          color: Color(0xFF2D2926),
          fontFamily: 'Georgia',
          fontSize: 28,
          height: 1.2,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        subtitle,
        style: const TextStyle(
          color: Color(0xFF817972),
          fontSize: 13,
          height: 1.5,
        ),
      ),
    ],
  );
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

const studioLookImages = <String, String>{
  'The Rose Heirloom': 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=850&q=82',
  'Ivory in Bloom': 'https://images.unsplash.com/photo-1593030761757-71fae45fa0e7?auto=format&fit=crop&w=850&q=82',
  'Garden Afterglow': 'https://images.unsplash.com/photo-1583391733956-6c78276477e7?auto=format&fit=crop&w=850&q=82',
  'Ruby Raaga': 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?auto=format&fit=crop&w=850&q=82',
  'Sunlit Zari': 'https://images.unsplash.com/photo-1599643478518-a784e5dc4c8f?auto=format&fit=crop&w=850&q=82',
  'Petal & Pearl': 'https://images.unsplash.com/photo-1617627143750-d86bc21e42bb?auto=format&fit=crop&w=850&q=82',
  'Moonlit Mogra': 'https://images.unsplash.com/photo-1519741497674-611481863552?auto=format&fit=crop&w=850&q=82',
  'The Emerald Baraat': 'https://images.unsplash.com/photo-1590736969955-71cc94901144?auto=format&fit=crop&w=850&q=82',
  'Champagne Gathering': 'https://images.unsplash.com/photo-1583391733981-849840c7c795?auto=format&fit=crop&w=850&q=82',
  'Gulabi Shaam': 'https://images.unsplash.com/photo-1610030469668-8e9f641aafc9?auto=format&fit=crop&w=850&q=82',
};
