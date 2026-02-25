class Doctor {
  final int id;
  final String name;
  final String specialty;
  final double rating;
  final String patients;
  final String experience;
  final String emoji;
  final bool available;
  final String workingTime;
  final int consultingFee;
  final int specialtyId;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.patients,
    required this.experience,
    required this.emoji,
    required this.available,
    required this.workingTime,
    required this.consultingFee,
    required this.specialtyId,
  });
}
