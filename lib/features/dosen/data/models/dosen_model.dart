class DosenModel {
  final String nama;
  final String nip;
  final String email;
  final String jurusan;
  final AddressModel? address;

  DosenModel({
    required this.nama,
    required this.nip,
    required this.email,
    required this.jurusan,
    this.address,
  });

  factory DosenModel.fromJson(Map<String, dynamic> json) {
    return DosenModel(
      nama: json['nama'] ?? '',
      nip: json['nip'] ?? '',
      email: json['email'] ?? '',
      jurusan: json['jurusan'] ?? '',
      address: json['address'] != null
          ? AddressModel.fromJson(Map<String, dynamic>.from(json['address']))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'nama': nama,
      'nip': nip,
      'email': email,
      'jurusan': jurusan,
    };
    if (address != null) map['address'] = address!.toJson();
    return map;
  }
}

class AddressModel {
  final String street;
  final String suite;
  final String city;
  final String zipcode;

  AddressModel({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      street: json['street'] ?? '',
      suite: json['suite'] ?? '',
      city: json['city'] ?? '',
      zipcode: json['zipcode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'suite': suite,
      'city': city,
      'zipcode': zipcode,
    };
  }
}
