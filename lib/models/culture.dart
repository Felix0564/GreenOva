class Culture {
  final int? id;
  final String nom;
  final String type;
  final double superficie;
  final String dateSemis;

  Culture({
    this.id, 
    required this.nom, 
    required this.type,
    required this.superficie, 
    required this.dateSemis,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id, 
      'nom': nom,
      'type': type, 
      'superficie': superficie, 
      'date_semis': dateSemis
    };
  }

  factory Culture.fromMap(Map<String, dynamic> map) {
    return Culture(
      id: map['id'],
      nom: map['nom'],
      type: map['type'],
      superficie: map['superficie'],
      dateSemis: map['date_semis'],
    );
  }
}