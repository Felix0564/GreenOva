class Activite {
  final int? id;
  final String type;
  final int nombre_ouvriers;
  final String description;
  final String date;
  final int? culture_id;

  Activite({this.id, required this.type, required this.nombre_ouvriers, required this.description, required this.date, required this.culture_id});

  Map<String, dynamic> toMap() {
    return {'id': id, 'type': type, 'nombre_ouvriers':nombre_ouvriers, 'description': description, 'date': date, 'culture_id': culture_id};
  }

  factory Activite.fromMap(Map<String, dynamic> map) {
    return Activite(
      id: map['id'],
      type: map['type'],
      nombre_ouvriers: map['nombre_ouvriers'],
      description: map['description'],
      date: map['date'],
      culture_id: map['culture_id'],
    );
  }
}
