class DonasiModel {
  final String id;
  final String nama;
  final String? deskripsi;
  final String? gambar;
  final double nominal;
  final bool fixAmount;
  final String? profilesId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DonasiModel({
    required this.id,
    required this.nama,
    this.deskripsi,
    this.gambar,
    this.nominal = 0,
    this.fixAmount = false,
    this.profilesId,
    this.createdAt,
    this.updatedAt,
  });

  factory DonasiModel.fromJson(Map<String, dynamic> json) {
    return DonasiModel(
      id: json['id'].toString(),
      nama: json['nama'] ?? '',
      deskripsi: json['deskripsi'],
      gambar: json['gambar'],
      nominal: double.tryParse(json['nominal'].toString()) ?? 0.0,
      fixAmount: json['fix_amount'] ?? false,
      profilesId: json['profiles_id'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'deskripsi': deskripsi,
      'gambar': gambar,
      'nominal': nominal,
      'fix_amount': fixAmount,
      'profiles_id': profilesId,
    };
  }
}
