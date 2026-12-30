import 'package:flutter/foundation.dart';

/// Metadata describing one of the 10 curated global heritage domains.
@immutable
class HeritageDomain {
  /// Creates a [HeritageDomain].
  const HeritageDomain({
    required this.id,
    required this.name,
    required this.region,
    required this.overview,
  });

  /// Unique heritage domain identifier.
  final String id;

  /// Title of the heritage tradition or civilization grouping.
  final String name;

  /// Canonical region string matching [HeritageTopic.region].
  final String region;

  /// Concise description of the heritage domain's cultural scope.
  final String overview;
}

/// Ten foundational heritage domains organizing the 40 curated topics.
const List<HeritageDomain> heritageDomains = <HeritageDomain>[
  HeritageDomain(
    id: 'heritage-01',
    name: 'Indus & South Asian Heritage',
    region: 'South Asia',
    overview:
        'Urban planning, hydraulic stepwells, rock-cut painting, and lost-wax metallurgy across the Indian subcontinent.',
  ),
  HeritageDomain(
    id: 'heritage-02',
    name: 'Mediterranean & Classical Antiquity',
    region: 'Mediterranean',
    overview:
        'Civic stone architecture, marine hydraulic concrete, and frescoed Aegean and Roman settlements.',
  ),
  HeritageDomain(
    id: 'heritage-03',
    name: 'Nile & North African Civilizations',
    region: 'North Africa & Nile Valley',
    overview:
        'Monumental masonry, papyrus scholarship, and Kushite ironworking along the Nile corridor.',
  ),
  HeritageDomain(
    id: 'heritage-04',
    name: 'East Asian Imperial & Artistic Traditions',
    region: 'East Asia',
    overview:
        'Papermaking, celadon ceramics, seismic timber joinery, and urushi lacquer restoration.',
  ),
  HeritageDomain(
    id: 'heritage-05',
    name: 'Mesoamerican & Andean Heritage',
    region: 'Americas',
    overview:
        'Interlocking Andean masonry, Maya astronomical calendars, chinampa agroecology, and knotted quipus.',
  ),
  HeritageDomain(
    id: 'heritage-06',
    name: 'Silk Road & Central Asian Crossroads',
    region: 'Central Asia & Silk Road',
    overview:
        'Overland caravanserais, Timurid glazed tilework, Sogdian trade networks, and Dunhuang manuscripts.',
  ),
  HeritageDomain(
    id: 'heritage-07',
    name: 'Islamic Golden Age Science & Design',
    region: 'Middle East & Islamic World',
    overview:
        'Multilingual scientific translation, quasicrystalline girih geometry, astrolabes, and qanat irrigation.',
  ),
  HeritageDomain(
    id: 'heritage-08',
    name: 'Sub-Saharan Kingdoms & Oral Traditions',
    region: 'Sub-Saharan Africa',
    overview:
        'Dry-stone monumental enclosures, Benin brass casting, Sahelian manuscripts, and griot memory.',
  ),
  HeritageDomain(
    id: 'heritage-09',
    name: 'Medieval & Renaissance European Guilds',
    region: 'Europe',
    overview:
        'Cathedral structural engineering, double-shell domes, illuminated manuscripts, and Venetian glasscraft.',
  ),
  HeritageDomain(
    id: 'heritage-10',
    name: 'Maritime & Oceanic Navigation Heritage',
    region: 'Oceania & Maritime',
    overview:
        'Non-instrument wayfinding, monsoon lateen rigging, clinker-built hulls, and Ming ocean fleets.',
  ),
];
