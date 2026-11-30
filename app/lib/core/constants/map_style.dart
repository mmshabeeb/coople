/// Minimal light Google Maps JSON style for Coople.
///
/// - Off-white / light-grey land (#F5F6F8)
/// - Crisp white roads (#FFFFFF) without heavy borders
/// - Soft muted water (#D4E6F1)
/// - Subtle grey locality labels (#7F8C8D)
/// - Default Google POIs, businesses, transit, and highway shields hidden
const String coopleMinimalMapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [{"color": "#F5F6F8"}]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#7F8C8D"}]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [{"color": "#FFFFFF"}, {"weight": 2}]
  },
  {
    "featureType": "administrative.locality",
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#7F8C8D"}]
  },
  {
    "featureType": "administrative.neighborhood",
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#7F8C8D"}]
  },
  {
    "featureType": "poi",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "poi.business",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "poi.park",
    "elementType": "geometry",
    "stylers": [{"color": "#EAECEF"}]
  },
  {
    "featureType": "poi.park",
    "elementType": "labels",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "road",
    "elementType": "geometry.fill",
    "stylers": [{"color": "#FFFFFF"}]
  },
  {
    "featureType": "road",
    "elementType": "geometry.stroke",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "road",
    "elementType": "labels.icon",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "road.highway",
    "elementType": "geometry.fill",
    "stylers": [{"color": "#FFFFFF"}]
  },
  {
    "featureType": "road.highway",
    "elementType": "geometry.stroke",
    "stylers": [{"color": "#EBEEF2"}, {"weight": 1}]
  },
  {
    "featureType": "road.highway",
    "elementType": "labels.icon",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "transit",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [{"color": "#D4E6F1"}]
  },
  {
    "featureType": "water",
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#7F8C8D"}]
  }
]
''';
