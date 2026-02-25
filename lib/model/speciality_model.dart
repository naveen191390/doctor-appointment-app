class Speciality {
  bool? status;
  List<Specialists>? specialists;

  Speciality({this.status, this.specialists});

  Speciality.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['specialists'] != null) {
      specialists = <Specialists>[];
      json['specialists'].forEach((v) {
        specialists!.add(new Specialists.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.specialists != null) {
      data['specialists'] = this.specialists!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Specialists {
  String? sId;
  String? name;
  String? icon;
  String? createdAt;
  String? updatedAt;
  int? iV;

  Specialists({
    this.sId,
    this.name,
    this.icon,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  Specialists.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    icon = json['icon'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['name'] = this.name;
    data['icon'] = this.icon;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    return data;
  }
}



// https://appointment-app-1-yxpa.onrender.com/api/specialists