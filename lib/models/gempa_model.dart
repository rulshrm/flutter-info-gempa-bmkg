class GempaModel {
  final String tanggal;
  final String jam;
  final String dateTime;
  final String coordinates;
  final String lintang;
  final String bujur;
  final String magnitude;
  final String kedalaman;
  final String wilayah;
  final String potensi;
  final String dirasakan;
  final String shakemap;

  GempaModel({
    required this.tanggal,
    required this.jam,
    required this.dateTime,
    required this.coordinates,
    required this.lintang,
    required this.bujur,
    required this.magnitude,
    required this.kedalaman,
    required this.wilayah,
    required this.potensi,
    required this.dirasakan,
    required this.shakemap,
  });

  factory GempaModel.fromJson(Map<String, dynamic> json) {
    return GempaModel(
      tanggal: json['Tanggal']?.toString() ?? '-',
      jam: json['Jam']?.toString() ?? '-',
      dateTime: json['DateTime']?.toString() ?? '',
      coordinates: json['Coordinates']?.toString() ?? '-',
      lintang: json['Lintang']?.toString() ?? '-',
      bujur: json['Bujur']?.toString() ?? '-',
      magnitude: json['Magnitude']?.toString() ?? '0.0',
      kedalaman: json['Kedalaman']?.toString() ?? '-',
      wilayah: json['Wilayah']?.toString() ?? '-',
      potensi: json['Potensi']?.toString() ?? '-',
      dirasakan: json['Dirasakan']?.toString() ?? '-',
      shakemap: json['Shakemap']?.toString() ?? '',
    );
  }

  double get magnitudeValue => double.tryParse(magnitude) ?? 0.0;

  String get shakemapUrl => shakemap.isNotEmpty
      ? 'https://data.bmkg.go.id/DataMKG/TEWS/$shakemap'
      : '';
}