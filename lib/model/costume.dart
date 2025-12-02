class Costume {
  final String nama;
  final String asal;
  final String deskripsi;
  final int hargaSewa;
  final String gambar;

  Costume({
    required this.nama,
    required this.asal,
    required this.deskripsi,
    required this.hargaSewa,
    required this.gambar,
  });

  factory Costume.fromJson(Map<String, dynamic> json) {
    return Costume(
      nama: json['nama'] ?? '',
      asal: json['asal'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      hargaSewa: (json['harga_sewa'] is int)
          ? json['harga_sewa']
          : int.tryParse('${json['harga_sewa']}') ?? 0,
      gambar: json['gambar'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'asal': asal,
    'deskripsi': deskripsi,
    'harga_sewa': hargaSewa,
    'gambar': gambar,
  };
}
