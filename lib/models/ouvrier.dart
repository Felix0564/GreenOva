class Ouvrier {
  final int? id;
  final String nom;
  final String contact;
  final String role;

  Ouvrier({
    this.id, 
    required this.nom, 
    required this.contact, 
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'contact': contact,
      'role': role,
    };
  }

  factory Ouvrier.fromMap(Map<String, dynamic> map) {
    return Ouvrier(
      id: map['id'],
      nom: map['nom'],
      contact: map['contact'],
      role: map['role'],
    );
  }
}
