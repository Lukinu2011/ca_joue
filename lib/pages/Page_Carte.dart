/// ============================================================================
/// Page_Carte.dart — Où les parties ont été jouées.
///
/// Contenu principal :
///  - _buildCarte() : carte OpenStreetMap (internet), un repère par lieu.
///  - _buildListe() : les lieux, visibles aussi sans réseau.
///  - _ouvrirLieu() : parties d'un lieu, et son nom à choisir.
///
/// Deux parties à moins de 50 m : le même lieu (models/lieu.dart).
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../gestionnaire_comptes.dart';
import '../l10n/l10n_ext.dart';
import '../localisation.dart';
import '../models/lieu.dart';
import '../partie_enregistree.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../widgets/barre_app.dart';

class Page_Carte extends StatefulWidget {
  const Page_Carte({super.key});

  /// Remplacées dans les tests, qui n'ont pas internet.
  @visibleForTesting
  static TileProvider? tuiles;

  @override
  State<Page_Carte> createState() => _Page_CarteState();
}

class _Page_CarteState extends State<Page_Carte> {
  static const double _zoomLieu = 16;

  final MapController _controleur = MapController();
  final List<LieuJoue> _lieux = LieuJoue.regrouper(
    GestionComptes.recupererToutesLesParties(),
  );

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  // ================= VALEURS =================
  LatLng _point(LieuJoue l) => LatLng(l.lieu.latitude, l.lieu.longitude);

  String _nom(int i) =>
      NomsLieux.pour(_lieux[i].lieu) ?? context.l10n.lieunumero(i + 1);

  static String _date(DateTime d) {
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(d.day)}.${deux(d.month)}.${d.year} '
        '${deux(d.hour)}:${deux(d.minute)}';
  }

  String _jeu(PartieEnregistree p) {
    final l = context.l10n;
    return switch (p.mode) {
      'mise' => l.mise,
      'pomme' => l.pomme,
      'rams' => l.rams,
      _ => l.jass,
    };
  }

  // ================= FENÊTRES =================
  Future<void> _renommer(int i) async {
    final lieu = _lieux[i].lieu;
    final saisie = TextEditingController(text: NomsLieux.pour(lieu));
    final nom = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.nomdulieu),
        content: TextField(
          controller: saisie,
          autofocus: true,
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.l10n.annuler),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(saisie.text),
            child: Text(ctx.l10n.valider),
          ),
        ],
      ),
    );
    if (nom == null) return;
    await NomsLieux.definir(lieu, nom);
    if (mounted) setState(() {});
  }

  void _ouvrirLieu(int i) => showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(_nom(i), style: AppTypography.title),
            subtitle: Text(ctx.l10n.nombreparties(_lieux[i].parties.length)),
            trailing: IconButton(
              tooltip: ctx.l10n.nomdulieu,
              icon: const Icon(Icons.edit, color: AppColors.edition),
              onPressed: () {
                Navigator.of(ctx).pop();
                _renommer(i);
              },
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final p in _lieux[i].parties)
                  ListTile(
                    dense: true,
                    title: Text(
                      p.nom.trim().isEmpty ? _jeu(p) : '${_jeu(p)} · ${p.nom}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body,
                    ),
                    trailing: Text(
                      _date(p.date),
                      style: AppTypography.caption,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  // ================= ÉLÉMENTS VISUELS =================
  Marker _buildRepere(int i) => Marker(
    point: _point(_lieux[i]),
    width: AppSizes.repereCarte,
    height: AppSizes.repereCarte,
    alignment: Alignment.topCenter,
    child: Semantics(
      button: true,
      label: _nom(i),
      child: GestureDetector(
        onTap: () => _ouvrirLieu(i),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            const Icon(
              Icons.location_on,
              size: AppSizes.repereCarte,
              color: AppColors.danger,
            ),
            Positioned(
              top: AppSpacing.sm,
              child: Container(
                width: AppIconSize.md,
                height: AppIconSize.md,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.blanc,
                  shape: BoxShape.circle,
                ),
                child: FittedBox(
                  child: Text(
                    '${_lieux[i].parties.length}',
                    style: AppTypography.captionStrong.copyWith(
                      color: AppColors.noir,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// Tous les lieux visibles à l'ouverture.
  Widget _buildCarte() => FlutterMap(
    mapController: _controleur,
    options: MapOptions(
      initialCenter: _point(_lieux.first),
      initialZoom: _zoomLieu - 2,
      initialCameraFit: _lieux.length < 2
          ? null
          : CameraFit.coordinates(
              coordinates: _lieux.map(_point).toList(),
              padding: const EdgeInsets.all(AppSizes.repereCarte),
              maxZoom: _zoomLieu,
            ),
      maxZoom: 19,
      interactionOptions: const InteractionOptions(
        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
      ),
    ),
    children: [
      TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        // Nom public de l'app, demandé par OpenStreetMap (« com.example.app »
        // est bloqué)
        userAgentPackageName: 'ca_joue',
        tileProvider: Page_Carte.tuiles,
      ),
      MarkerLayer(
        markers: [for (var i = 0; i < _lieux.length; i++) _buildRepere(i)],
      ),
      // Mention demandée par OpenStreetMap
      const SimpleAttributionWidget(
        source: Text('OpenStreetMap contributors', style: AppTypography.caption),
      ),
    ],
  );

  Widget _buildListe() => ListView.builder(
    itemCount: _lieux.length,
    itemBuilder: (context, i) => ListTile(
      leading: const Icon(Icons.location_on, color: AppColors.danger),
      title: Text(
        _nom(i),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.bodyStrong,
      ),
      subtitle: Text(
        context.l10n.nombreparties(_lieux[i].parties.length),
        style: AppTypography.caption,
      ),
      trailing: IconButton(
        tooltip: context.l10n.voirparties,
        icon: const Icon(Icons.list),
        onPressed: () => _ouvrirLieu(i),
      ),
      onTap: () => _controleur.move(_point(_lieux[i]), _zoomLieu),
    ),
  );

  Widget _buildVide() => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Text(
        Localisation.active
            ? context.l10n.aucunlieu
            : context.l10n.aucunlieudesactive,
        textAlign: TextAlign.center,
        style: AppTypography.body,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BarreApp(context.l10n.cartedesparties),
    body: SafeArea(
      top: false,
      child: _lieux.isEmpty
          ? _buildVide()
          : Column(
              children: [
                Expanded(flex: 3, child: _buildCarte()),
                const Divider(height: 1),
                Expanded(flex: 2, child: _buildListe()),
              ],
            ),
    ),
  );
}
