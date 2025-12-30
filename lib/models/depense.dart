class Depense {
  final int? id;
  final String type;
  final double montant;
  final String date;
  final String? description;

  Depense({
    this.id,
    required this.type,
    required this.montant,
    required this.date,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'montant': montant,
      'date': date,
      'description': description,
    };
  }

  factory Depense.fromMap(Map<String, dynamic> map) {
    return Depense(
      id: map['id'],
      type: map['type'],
      montant: map['montant'],
      date: map['date'],
      description: map['description'],
    );
  }
}
