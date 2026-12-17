import 'package:coach_studio/features/athlete/domain/entities/athlete_program_assignment.dart';
import 'package:coach_studio/features/athlete/domain/enums/gender.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/program_goal.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/program_level.dart';

class Athlete {
  final String id;
  final String coachId;
  final String firstName;
  final String lastName;
  final Gender? gender;
  final DateTime? dateOfBirth;
  final String? phone;
  final String? email;
  final int? heightCm;
  final double? weightKg;
  final ProgramGoal? fitnessGoal;
  final ProgramLevel? experienceLevel;
  final String? injuries;
  final String? physicalLimitations;
  final String? coachNotes;
  final bool isArchived;
  final DateTime? archivedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final AthleteProgramAssignment? currentAssignment;

  const Athlete({
    required this.id,
    required this.coachId,
    required this.firstName,
    required this.lastName,
    this.gender,
    this.dateOfBirth,
    this.phone,
    this.email,
    this.heightCm,
    this.weightKg,
    this.fitnessGoal,
    this.experienceLevel,
    this.injuries,
    this.physicalLimitations,
    this.coachNotes,
    this.isArchived = false,
    this.archivedAt,
    this.createdAt,
    this.updatedAt,
    this.currentAssignment,
  });

  String get fullName => '$firstName $lastName'.trim();

  int? get age {
    final dob = dateOfBirth;
    if (dob == null) return null;
    final now = DateTime.now();
    var years = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      years--;
    }
    return years;
  }

  /// Copy with the "personal info" group replaced. Every argument is
  /// REQUIRED and used as-is (a null clears the optional value), so a
  /// cleared field can never be silently kept; everything outside the group
  /// is carried over unchanged.
  Athlete withPersonalInfo({
    required String firstName,
    required String lastName,
    required Gender? gender,
    required DateTime? dateOfBirth,
    required String? phone,
    required String? email,
  }) {
    return Athlete(
      id: id,
      coachId: coachId,
      firstName: firstName,
      lastName: lastName,
      gender: gender,
      dateOfBirth: dateOfBirth,
      phone: phone,
      email: email,
      heightCm: heightCm,
      weightKg: weightKg,
      fitnessGoal: fitnessGoal,
      experienceLevel: experienceLevel,
      injuries: injuries,
      physicalLimitations: physicalLimitations,
      coachNotes: coachNotes,
      isArchived: isArchived,
      archivedAt: archivedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      currentAssignment: currentAssignment,
    );
  }

  /// Copy with the "physical info" group replaced (same contract as
  /// [withPersonalInfo]).
  Athlete withPhysicalInfo({
    required int? heightCm,
    required double? weightKg,
    required ProgramGoal? fitnessGoal,
    required ProgramLevel? experienceLevel,
    required String? injuries,
    required String? physicalLimitations,
    required String? coachNotes,
  }) {
    return Athlete(
      id: id,
      coachId: coachId,
      firstName: firstName,
      lastName: lastName,
      gender: gender,
      dateOfBirth: dateOfBirth,
      phone: phone,
      email: email,
      heightCm: heightCm,
      weightKg: weightKg,
      fitnessGoal: fitnessGoal,
      experienceLevel: experienceLevel,
      injuries: injuries,
      physicalLimitations: physicalLimitations,
      coachNotes: coachNotes,
      isArchived: isArchived,
      archivedAt: archivedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      currentAssignment: currentAssignment,
    );
  }
}
