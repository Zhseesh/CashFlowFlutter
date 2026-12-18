class Wallet {
  final int? id;
  final String name;
  final int createdAt;
  final String iconName;
  final String colorHex;

  const Wallet({
    this.id,
    required this.name,
    required this.createdAt,
    this.iconName = 'wallet',
    this.colorHex = '#FFB400',
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'created_at': createdAt,
        'icon_name': iconName,
        'color_hex': colorHex,
      };

  factory Wallet.fromMap(Map<String, dynamic> m) => Wallet(
        id: m['id'] as int?,
        name: m['name'] as String,
        createdAt: m['created_at'] as int,
        iconName: m['icon_name'] as String? ?? 'wallet',
        colorHex: m['color_hex'] as String? ?? '#FFB400',
      );

  Wallet copyWith({
    int? id,
    String? name,
    int? createdAt,
    String? iconName,
    String? colorHex,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
    );
  }
}
