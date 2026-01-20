class Menu {
  final int? id;
  final String namaMenu;
  final int harga;

  Menu({
    this.id,
    required this.namaMenu,
    required this.harga,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'namaMenu': namaMenu,
      'harga': harga,
    };
  }

  factory Menu.fromMap(Map<String, dynamic> map) {
    return Menu(
      id: map['id'],
      namaMenu: map['namaMenu'],
      harga: map['harga'],
    );
  }
}

