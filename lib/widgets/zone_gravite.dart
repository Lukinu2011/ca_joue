/// ============================================================================
/// zone_gravite.dart — Zone dont les éléments peuvent tomber et se cogner.
///
/// Contenu principal :
///  - ZoneGravite : colonne en haut de la page ; quand `active` passe à true, chaque
///    enfant devient un objet physique (inclinaison, secousses, doigt) ;
///    quand `impulsions` augmente, ils sont projetés dans tous les sens.
///    Les objets de `pluie` tombent du haut au même moment.
///  - _Monde : simulation (corps, murs, doigt, chocs), sans aucun widget ;
///    poids, gravité, rebond et forces suivent ReglageChute.
///  - _ZoneGraviteState._ecouterCapteurs() : gravité, secousses, rotations.
///
/// Rien n'est enregistré : `active` à false, ou quitter la page, remet tout
/// en place.
/// ============================================================================
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:forge2d/forge2d.dart' as f2;
import 'package:sensors_plus/sensors_plus.dart';

import '../main.dart' show orientationsApp;
import '../models/reglage_chute.dart';

class ZoneGravite extends StatefulWidget {
  final bool active;

  /// Chaque augmentation pendant la chute projette les enfants.
  final int impulsions;

  /// Leur nombre ne doit pas changer pendant la chute.
  final List<Widget> enfants;

  /// Espace entre les enfants tant que la zone est inactive.
  final double espacement;

  /// Objets de taille [taillePluie] qui entrent par le haut au départ de la
  /// chute. Leur nombre ne doit pas changer pendant celle-ci.
  final List<Widget> pluie;
  final Size taillePluie;

  const ZoneGravite({
    super.key,
    required this.active,
    this.impulsions = 0,
    required this.enfants,
    this.espacement = 0,
    this.pluie = const [],
    this.taillePluie = Size.zero,
  });

  @override
  State<ZoneGravite> createState() => _ZoneGraviteState();
}

class _ZoneGraviteState extends State<ZoneGravite>
    with SingleTickerProviderStateMixin {
  static const _delaiVibration = Duration(milliseconds: 100);

  late final List<GlobalKey> _cles = [
    for (final _ in widget.enfants) GlobalKey(),
  ];
  late final Ticker _ticker = createTicker(_avancer);
  Duration _derniereVibration = -_delaiVibration;
  final List<StreamSubscription<Object>> _capteurs = [];
  _Monde? _monde;
  Duration _dernierTemps = Duration.zero;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    if (widget.active) _preparerDemarrage();
  }

  @override
  void didUpdateWidget(ZoneGravite ancien) {
    super.didUpdateWidget(ancien);
    if (widget.active && !ancien.active) _preparerDemarrage();
    if (!widget.active && _monde != null) _ranger();
    if (widget.impulsions > ancien.impulsions) _monde?.projeter();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Faux quand une autre page recouvre celle-ci : le ticker s'arrête seul
    _visible = TickerMode.valuesOf(context).enabled;
    _ecouterCapteurs();
  }

  @override
  void dispose() {
    _arreterCapteurs();
    _ticker.dispose();
    if (_monde != null) SystemChrome.setPreferredOrientations(orientationsApp);
    super.dispose();
  }

  /// Attend la fin de l'image en cours : les enfants doivent être mesurables.
  void _preparerDemarrage() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.active && _monde == null) _demarrer();
      });

  void _demarrer() {
    final zone = context.findRenderObject()! as RenderBox;
    final places = [
      for (final cle in _cles)
        if (cle.currentContext!.findRenderObject() case final RenderBox b)
          b.localToGlobal(Offset.zero, ancestor: zone) & b.size,
    ];
    setState(() {
      _monde = _Monde(
        places,
        _surChoc,
        pluie: widget.pluie.length,
        taillePluie: widget.taillePluie,
        largeur: zone.size.width,
      );
    });
    // Les axes du capteur suivent le téléphone, pas l'écran : à l'envers,
    // les boutons tomberaient vers le haut
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _ecouterCapteurs();
    _ticker.start();
  }

  /// Arrête tout : les enfants reprennent leur place dans la colonne.
  void _ranger() {
    _ticker.stop();
    _arreterCapteurs();
    _monde = null;
    _dernierTemps = Duration.zero;
    _derniereVibration = -_delaiVibration;
    SystemChrome.setPreferredOrientations(orientationsApp);
  }

  /// Écoute les capteurs pendant la chute, si la page est visible. Sans
  /// capteur, la gravité reste dirigée vers le bas de l'écran.
  void _ecouterCapteurs() {
    final monde = _monde;
    final disponible =
        kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (monde == null || !disponible) return;
    if (!_visible) return _arreterCapteurs();
    if (_capteurs.isNotEmpty) return;
    const periode = SensorInterval.gameInterval;
    _capteurs.addAll([
      // Le capteur mesure la réaction au poids, donc l'inverse de la chute ;
      // son axe y monte alors que celui de l'écran descend
      accelerometerEventStream(samplingPeriod: periode).listen(
        (e) => monde.accelerer(-e.x, e.y),
        onError: (_) {},
        cancelOnError: true,
      ),
      gyroscopeEventStream(
        samplingPeriod: periode,
      ).listen((e) => monde.pivoter(e.z), onError: (_) {}, cancelOnError: true),
    ]);
  }

  void _arreterCapteurs() {
    for (final capteur in _capteurs) {
      capteur.cancel();
    }
    _capteurs.clear();
    _monde?.oublierMouvement();
  }

  void _avancer(Duration temps) {
    final ecoule = (temps - _dernierTemps).inMicroseconds / 1e6;
    _dernierTemps = temps;
    setState(() => _monde!.avancer(ecoule));
  }

  void _surChoc() {
    if (_dernierTemps - _derniereVibration < _delaiVibration) return;
    _derniereVibration = _dernierTemps;
    HapticFeedback.mediumImpact();
  }

  /// Position du doigt dans la zone, même si l'interface est mise à l'échelle.
  Offset _dansLaZone(Offset position) =>
      (context.findRenderObject()! as RenderBox).globalToLocal(position);

  Widget _buildEnfant(int i) =>
      KeyedSubtree(key: _cles[i], child: widget.enfants[i]);

  Widget _buildColonne() => Padding(
    padding: EdgeInsets.only(top: widget.espacement),
    child: Column(
      spacing: widget.espacement,
      children: [for (var i = 0; i < _cles.length; i++) _buildEnfant(i)],
    ),
  );

  Widget _buildObjet(_Monde monde, int i, Widget objet) => Positioned.fromRect(
    rect: monde.place(i),
    child: Transform.rotate(
      angle: monde.angle(i),
      child: GestureDetector(
        onPanStart: (d) => monde.attraper(i, _dansLaZone(d.globalPosition)),
        onPanUpdate: (d) => monde.tirer(i, _dansLaZone(d.globalPosition)),
        onPanEnd: (_) => monde.lacher(i),
        onPanCancel: () => monde.lacher(i),
        child: objet,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final monde = _monde;
    if (monde == null) return SizedBox.expand(child: _buildColonne());
    final bas = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (_, contraintes) {
        final zone = contraintes.biggest;
        monde.limiter(Size(zone.width, zone.height - bas));
        return Stack(
          children: [
            for (final (i, objet) in widget.pluie.indexed)
              _buildObjet(monde, _cles.length + i, objet),
            for (var i = 0; i < _cles.length; i++)
              _buildObjet(monde, i, _buildEnfant(i)),
          ],
        );
      },
    );
  }
}

/// Simulation physique. Les échanges se font en points de l'écran ; le moteur
/// calcule en mètres, avec l'axe y vers le bas comme à l'écran.
class _Monde extends f2.ContactListener {
  static const double _pointsParMetre = 100;

  /// Assez court pour que les boutons, larges, ne dépassent pas du bord.
  static const double _pas = 1 / 120;

  /// Temps rattrapé au plus en une image (ex. retour d'une autre page).
  static const double _retardMax = 0.1;

  /// Rend la chute plus vive que la gravité réelle à cette échelle.
  static const double _forceGravite = 3;

  /// Effet des secousses et des coups de poignet.
  static const double _forceSecousse = 9;
  static const double _forcePivot = 2;

  /// Part de chaque mesure qui compte comme un changement d'inclinaison.
  static const double _lissage = 0.15;

  /// Vitesse (m/s) donnée par un nouvel appui.
  static const double _vitesseImpulsion = 16;

  /// Une impulsion s'écarte d'au moins ce sinus (environ 17°) d'un obstacle.
  static const double _ecartMin = 0.3;

  /// Vitesse d'impact (m/s) à partir de laquelle un choc est signalé.
  static const double _vitesseChoc = 3;

  /// Rotation de départ (rad/s) : sans elle, un téléphone bien droit ferait
  /// tomber les boutons à plat, les uns sur les autres.
  static const double _elan = 1.5;

  /// Coins coupés, proches de l'arrondi des boutons de menu.
  static const double _coin = 5;
  static const double _epaisseurMur = 200;

  /// Hauteur des murs de côté au-dessus de la zone, où attend la pluie.
  static const double _hauteurPluie = 2000;

  /// Vitesse maximale (m/s) de la pluie jusqu'à son entrée dans la zone.
  static const double _vitesseEntree = 10;

  /// Catégories de collision : la pluie traverse le plafond pour entrer.
  static const int _plafond = 2;

  final VoidCallback surChoc;
  final List<Size> _tailles;
  // Lus une fois : ils ne changent pas pendant une chute
  final double _gravite = _forceGravite * ReglageChute.gravite.facteur;
  final double _rebond = ReglageChute.rebond.facteur;
  final double _secousses = ReglageChute.secousses.facteur;
  final double _impulsion = _vitesseImpulsion * ReglageChute.impulsion.facteur;
  late final f2.World _monde = f2.World(f2.Vector2(0, 9.81 * _gravite));
  final List<f2.Body> _corps = [];
  final Map<int, f2.MouseJoint> _doigts = {};
  late f2.Body _murs = _monde.createBody(f2.BodyDef());
  Size _limites = Size.zero;
  double _reste = 0;
  final Random _hasard = Random();
  f2.Vector2? _inclinaison;
  double? _rotation;

  /// Corps de la pluie, trop légers pour faire vibrer entre eux.
  final Set<f2.Body> _pluie = {};

  /// Corps de la pluie qui ne sont pas encore entrés dans la zone.
  final Set<f2.Body> _entrants = {};

  _Monde(
    List<Rect> places,
    this.surChoc, {
    required int pluie,
    required Size taillePluie,
    required double largeur,
  }) : _tailles = [
         for (final p in places) p.size,
         for (var i = 0; i < pluie; i++) taillePluie,
       ] {
    _monde
      ..setAllowSleep(false)
      ..setContactListener(this);
    for (final (i, place) in places.indexed) {
      _corps.add(
        _creerCorps(place, poids: ReglageChute.poidsBoutons.facteur)
          ..angularVelocity = i.isEven ? _elan : -_elan,
      );
    }
    for (var i = 0; i < pluie; i++) {
      _corps.add(_creerPluie(i, taillePluie, largeur));
    }
  }

  static f2.Vector2 _metres(Offset o) =>
      f2.Vector2(o.dx / _pointsParMetre, o.dy / _pointsParMetre);

  Offset _centre(int i) =>
      Offset(_corps[i].position.x, _corps[i].position.y) * _pointsParMetre;

  Rect place(int i) => Rect.fromCenter(
    center: _centre(i),
    width: _tailles[i].width,
    height: _tailles[i].height,
  );

  double angle(int i) => _corps[i].angle;

  f2.Body _creerCorps(Rect place, {required double poids}) {
    final x = place.width / 2, y = place.height / 2;
    final forme = f2.PolygonShape()
      ..set([
        for (final (dx, dy) in [
          (x - _coin, -y),
          (x, _coin - y),
          (x, y - _coin),
          (x - _coin, y),
          (_coin - x, y),
          (-x, y - _coin),
          (-x, _coin - y),
          (_coin - x, -y),
        ])
          _metres(Offset(dx, dy)),
      ]);
    return _monde.createBody(
      f2.BodyDef(
        type: f2.BodyType.dynamic,
        position: _metres(place.center),
        bullet: true,
        angularDamping: 0.5,
      ),
    )..createFixture(
      f2.FixtureDef(forme, density: poids, friction: 0.3, restitution: _rebond),
    );
  }

  /// Corps placé au-dessus de la zone, donc invisible : les suivants sont de
  /// plus en plus haut, pour arriver l'un après l'autre.
  f2.Body _creerPluie(int i, Size taille, double largeur) {
    final diagonale = taille.bottomRight(Offset.zero).distance;
    final x =
        diagonale / 2 + _hasard.nextDouble() * max(0, largeur - diagonale);
    final corps =
        _creerCorps(
            Rect.fromCenter(
              center: Offset(x, -diagonale * (i + 0.5)),
              width: taille.width,
              height: taille.height,
            ),
            poids: ReglageChute.poidsCartes.facteur,
          )
          ..setTransform(
            _metres(Offset(x, -diagonale * (i + 0.5))),
            _hasard.nextDouble() * 2 * pi,
          )
          ..angularVelocity = 6 * _hasard.nextDouble() - 3
          // Entre toujours par le haut : téléphone à plat, gravité à zéro
          ..gravityOverride = f2.Vector2(0, 9.81 * _forceGravite);
    corps.fixtures.first.filterData = f2.Filter()..maskBits = 0xFFFF ^ _plafond;
    _pluie.add(corps);
    _entrants.add(corps);
    return corps;
  }

  /// Une fois entré en entier, un corps se comporte comme les autres. Avant,
  /// sa vitesse est limitée : trop rapides, ils s'enfonceraient les uns dans
  /// les autres.
  void _faireEntrer() => _entrants.removeWhere((corps) {
    final i = _corps.indexOf(corps);
    final diagonale = _tailles[i].bottomRight(Offset.zero).distance;
    if (_centre(i).dy < diagonale / 2) {
      final vitesse = corps.linearVelocity.length;
      if (vitesse > _vitesseEntree) {
        corps.linearVelocity =
            corps.linearVelocity * (_vitesseEntree / vitesse);
      }
      return false;
    }
    corps
      ..gravityOverride = null
      ..fixtures.first.filterData = f2.Filter();
    return true;
  });

  /// Place les murs autour de la zone ; sans effet si elle n'a pas changé.
  void limiter(Size zone) {
    if (zone == _limites || zone.isEmpty) return;
    _limites = zone;
    _monde.destroyBody(_murs);
    _murs = _monde.createBody(f2.BodyDef());
    final (l, h, e) = (zone.width, zone.height, _epaisseurMur);
    for (final (i, mur) in [
      Rect.fromLTRB(-e, -e, l + e, 0),
      Rect.fromLTRB(-e, h, l + e, h + e),
      Rect.fromLTRB(-e, -_hauteurPluie, 0, h),
      Rect.fromLTRB(l, -_hauteurPluie, l + e, h),
    ].indexed) {
      final forme = f2.PolygonShape()
        ..setAsBox(
          mur.width / 2 / _pointsParMetre,
          mur.height / 2 / _pointsParMetre,
          _metres(mur.center),
          0,
        );
      _murs.createFixture(
        f2.FixtureDef(
          forme,
          friction: 0.3,
          filter: f2.Filter()..categoryBits = i == 0 ? _plafond : 1,
        ),
      );
    }
    _ramener();
  }

  /// Remet dans la zone un corps qui en serait sorti (zone rétrécie).
  void _ramener() {
    for (var i = 0; i < _corps.length; i++) {
      if (_entrants.contains(_corps[i])) continue;
      final centre = _centre(i);
      if ((Offset.zero & _limites).contains(centre)) continue;
      final marge = min(_tailles[i].shortestSide, _limites.shortestSide) / 2;
      _corps[i]
        ..setTransform(
          _metres(
            Offset(
              centre.dx.clamp(marge, _limites.width - marge),
              centre.dy.clamp(marge, _limites.height - marge),
            ),
          ),
          angle(i),
        )
        ..linearVelocity = f2.Vector2.zero();
    }
  }

  /// Mesure de l'accéléromètre, dans les axes de l'écran. La partie lente est
  /// l'inclinaison ; ce qui s'en écarte est une secousse, amplifiée.
  void accelerer(double x, double y) {
    final mesure = f2.Vector2(x, y);
    final inclinaison = _inclinaison == null
        ? mesure
        : _inclinaison! + (mesure - _inclinaison!) * _lissage;
    _inclinaison = inclinaison;
    _monde.gravity =
        inclinaison * _gravite +
        (mesure - inclinaison) * (_forceSecousse * _secousses);
  }

  /// Vitesse de rotation du téléphone à plat dans l'écran (rad/s, gyroscope).
  /// Par inertie, les corps gardent leur mouvement quand le téléphone pivote :
  /// vus de l'écran, ils tournent donc dans l'autre sens autour de son centre.
  void pivoter(double rotation) {
    final ecart =
        (rotation - (_rotation ?? rotation)) * _forcePivot * _secousses;
    _rotation = rotation;
    final milieu = _metres(_limites.center(Offset.zero));
    for (final corps in _corps) {
      final bras = corps.position - milieu;
      corps
        ..linearVelocity =
            corps.linearVelocity + f2.Vector2(-bras.y, bras.x) * ecart
        ..angularVelocity = corps.angularVelocity + ecart;
    }
  }

  /// À l'arrêt des capteurs : la prochaine mesure repart de zéro.
  void oublierMouvement() {
    _inclinaison = null;
    _rotation = null;
  }

  /// Projette les corps dans des directions réparties tout autour, au hasard.
  void projeter() {
    final depart = _hasard.nextDouble() * 2 * pi;
    for (final (i, corps) in _corps.indexed) {
      if (_entrants.contains(corps)) continue;
      final voulue = depart + i * 2 * pi / _corps.length;
      corps
        ..linearVelocity = _directionLibre(corps, voulue) * _impulsion
        ..angularVelocity =
            (_hasard.nextBool() ? 1 : -1) * (2 + 6 * _hasard.nextDouble());
    }
  }

  /// Direction la plus proche de [voulue] qui écarte le corps des murs et des
  /// voisins qu'il touche. S'il est coincé dans un tas, il part à l'opposé des
  /// murs et de la gravité : tout le tas se soulève au lieu de se bloquer. Un
  /// bouton ignore la pluie, qu'il repousse.
  f2.Vector2 _directionLibre(f2.Body corps, double voulue) {
    final murs = <f2.Vector2>[], voisins = <f2.Vector2>[];
    for (final contact in corps.contacts) {
      if (!contact.isTouching()) continue;
      final manifold = f2.WorldManifold();
      contact.getWorldManifold(manifold);
      // La normale va du corps A vers le corps B
      final enB = contact.bodyB == corps;
      final autre = enB ? contact.bodyA : contact.bodyB;
      if (_pluie.contains(autre) && !_pluie.contains(corps)) continue;
      (autre == _murs ? murs : voisins).add(
        enB ? manifold.normal : -manifold.normal,
      );
    }
    final poids = _monde.gravity;
    final haut = [if (poids.length > 1) -poids.normalized()];
    for (final sorties in [
      [...murs, ...voisins],
      [...murs, ...haut],
      murs,
    ]) {
      for (var n = 0; n < 36; n++) {
        // 0, +1, -1, +2, -2… : de la plus proche à la plus éloignée
        final a = voulue + (n.isOdd ? 1 : -1) * ((n + 1) ~/ 2) * pi / 18;
        final direction = f2.Vector2(cos(a), sin(a));
        if (sorties.every((s) => direction.dot(s) >= _ecartMin)) {
          return direction;
        }
      }
    }
    return f2.Vector2(cos(voulue), sin(voulue));
  }

  void avancer(double secondes) {
    if (_limites.isEmpty) return; // murs pas encore placés
    _reste += min(secondes, _retardMax);
    while (_reste >= _pas) {
      _reste -= _pas;
      _monde.stepDt(_pas);
      _faireEntrer();
    }
    _ramener();
  }

  void attraper(int i, Offset doigt) {
    lacher(i);
    final corps = _corps[i];
    final lien = f2.MouseJoint(
      f2.MouseJointDef()
        ..bodyA = _murs
        ..bodyB = corps
        ..target.setFrom(_metres(doigt))
        ..maxForce = 600 * corps.mass
        ..frequencyHz = 6,
    );
    _monde.createJoint(lien);
    _doigts[i] = lien;
  }

  void tirer(int i, Offset doigt) => _doigts[i]?.setTarget(_metres(doigt));

  void lacher(int i) {
    final lien = _doigts.remove(i);
    if (lien != null) _monde.destroyJoint(lien);
  }

  /// Seul le début d'un contact compte : un bouton posé, ou tenu contre un
  /// bord par le doigt, ne fait pas vibrer en continu.
  @override
  void beginContact(f2.Contact contact) {
    bool leger(f2.Body corps) => corps == _murs || _pluie.contains(corps);
    if (leger(contact.bodyA) && leger(contact.bodyB)) return;
    final manifold = f2.WorldManifold();
    contact.getWorldManifold(manifold);
    final point = manifold.points.first;
    final ecart =
        contact.bodyA.linearVelocityFromWorldPoint(point) -
        contact.bodyB.linearVelocityFromWorldPoint(point);
    if (ecart.dot(manifold.normal).abs() >= _vitesseChoc) surChoc();
  }
}
