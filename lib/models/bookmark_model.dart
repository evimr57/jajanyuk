class BookmarkModel {
  int? id;
  int userId;
  String placeId;
  String namaTempat;
  String? alamat;
  String? fotoUrl;
  double? rating;

  BookmarkModel({
    this.id,
    required this.userId,
    required this.placeId,
    required this.namaTempat,
    this.alamat,
    this.fotoUrl,
    this.rating,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'place_id': placeId,
      'nama_tempat': namaTempat,
      'alamat': alamat,
      'foto_url': fotoUrl,
      'rating': rating,
    };
  }

  factory BookmarkModel.fromMap(Map<String, dynamic> map) {
    return BookmarkModel(
      id: map['id'],
      userId: map['user_id'],
      placeId: map['place_id'],
      namaTempat: map['nama_tempat'],
      alamat: map['alamat'],
      fotoUrl: map['foto_url'],
      rating: map['rating'],
    );
  }
}
