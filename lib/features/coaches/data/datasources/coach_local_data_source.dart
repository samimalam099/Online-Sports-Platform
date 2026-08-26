import '../../../grounds/domain/entities/ground_enums.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../domain/entities/coach.dart';
import '../../domain/entities/coach_academy_association.dart';
import '../../domain/entities/coach_booking.dart';
import '../../domain/entities/coach_enums.dart';
import '../../domain/entities/coach_experience.dart';
import '../../domain/entities/coach_pricing_plan.dart';
import '../../domain/entities/coach_qualification.dart';
import '../../domain/entities/coach_report.dart';
import '../../domain/entities/coach_review.dart';
import '../../domain/entities/coach_slot_reservation.dart';
import '../../domain/entities/coach_verification.dart';

class CoachLocalDataSource {
  final List<Coach> _coaches = [];
  final Map<String, List<TimeSlot>> _availability =
      {}; // key: "${coachId}_${date}"
  final List<CoachSlotReservation> _reservations = [];
  final List<CoachBooking> _bookings = [];
  final Map<String, List<CoachReview>> _reviews = {};
  final List<CoachReport> _reports = [];

  CoachLocalDataSource() {
    _initDemoData();
  }

  void _initDemoData() {
    // Coach 1: Rahul Sharma (Cricket Batting Specialist)
    final coach1 = Coach(
      id: 'coach_1',
      name: 'Rahul Sharma',
      profileImage:
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=800&q=80',
      bio:
          'Professional cricket coach with over 8 years of high-performance coaching experience. Focused on biomechanics, shot selection, and mental toughness for batsmen.',
      coachingPhilosophy:
          'Mastering fundamentals builds natural confidence on the pitch. Technique first, power follows.',
      sports: ['cricket'],
      specializations: [
        'Batting Technique',
        'Spin Facing',
        'Power Hitting',
        'Match Mindset'
      ],
      experienceYears: 8,
      skillLevels: [
        SkillLevel.beginner,
        SkillLevel.intermediate,
        SkillLevel.advanced,
        SkillLevel.professional
      ],
      languages: ['Hindi', 'English'],
      coachingTypes: [
        CoachingType.oneToOne,
        CoachingType.group,
        CoachingType.academy,
        CoachingType.homeVisit
      ],
      rating: 4.8,
      reviewCount: 126,
      verificationStatus: VerificationStatus.verified,
      city: 'Jaipur',
      state: 'Rajasthan',
      latitude: 26.9124,
      longitude: 75.7873,
      serviceAreas: [
        'Vaishali Nagar',
        'C-Scheme',
        'Malviya Nagar',
        'Mansarovar'
      ],
      qualifications: const [
        CoachQualification(
          id: 'q_1_1',
          coachId: 'coach_1',
          title: 'High Performance Level 2 Coaching Certification',
          issuer: 'National Sports Federation',
          year: 2018,
          verificationStatus: VerificationStatus.verified,
        ),
        CoachQualification(
          id: 'q_1_2',
          coachId: 'coach_1',
          title: 'Sports Biomechanics & Video Analysis Specialist',
          issuer: 'International Coaching Council',
          year: 2020,
          verificationStatus: VerificationStatus.verified,
        ),
      ],
      experiences: const [
        CoachExperience(
          id: 'exp_1_1',
          coachId: 'coach_1',
          organization: 'Apex Cricket Center',
          role: 'Head Batting Coach',
          startDate: '2021',
          endDate: 'Present',
          description:
              'Leading youth development and elite batsman preparation programs.',
        ),
        CoachExperience(
          id: 'exp_1_2',
          coachId: 'coach_1',
          organization: 'Rajasthan Regional Sports Club',
          role: 'Assistant Coach',
          startDate: '2017',
          endDate: '2021',
          description:
              'Coached U-19 junior teams in state-level tournament campaigns.',
        ),
      ],
      academyAssociations: const [
        CoachAcademyAssociation(
          id: 'assoc_1_1',
          coachId: 'coach_1',
          academyId: 'academy_1',
          academyName: 'Royal Rajasthan Cricket Academy',
          role: 'Senior Batting Specialist',
          status: VerificationStatus.verified,
          startDate: '2021',
          isVerified: true,
        ),
      ],
      pricingPlans: const [
        CoachPricingPlan(
          id: 'plan_1_1',
          coachId: 'coach_1',
          coachingType: CoachingType.oneToOne,
          durationInMinutes: 60,
          priceInPaise: 80000, // ₹800
          description: '1-on-1 intensive video-analyzed batting session.',
        ),
        CoachPricingPlan(
          id: 'plan_1_2',
          coachId: 'coach_1',
          coachingType: CoachingType.group,
          durationInMinutes: 90,
          priceInPaise: 45000, // ₹450
          description: 'Small group net session (max 4 players).',
        ),
        CoachPricingPlan(
          id: 'plan_1_3',
          coachId: 'coach_1',
          coachingType: CoachingType.homeVisit,
          durationInMinutes: 60,
          priceInPaise: 120000, // ₹1,200
          description: 'Personal home visit net session with mobile net kit.',
        ),
      ],
      verifications: const [
        CoachVerification(
          coachId: 'coach_1',
          verificationType: VerificationType.identity,
          status: VerificationStatus.verified,
          verificationReference: 'REF-ID-9921',
        ),
        CoachVerification(
          coachId: 'coach_1',
          verificationType: VerificationType.qualification,
          status: VerificationStatus.verified,
          verificationReference: 'REF-QUAL-4412',
        ),
      ],
      startingPriceInPaise: 45000,
      createdAt: DateTime.now().subtract(const Duration(days: 180)),
      updatedAt: DateTime.now(),
    );

    // Coach 2: Vikram Rathore (Badminton Coach)
    final coach2 = Coach(
      id: 'coach_2',
      name: 'Vikram Rathore',
      profileImage:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=800&q=80',
      bio:
          'Ex-state badminton singles player with 10+ years coaching experience. Specialist in footwork drills, smash angles, and endurance conditioning.',
      coachingPhilosophy:
          'Agility wins rallies. Master court coverage to dominate your opponent.',
      sports: ['badminton'],
      specializations: [
        'Footwork Dynamics',
        'Attacking Smashes',
        'Drop Shot Precision',
        'Stamina & Agility'
      ],
      experienceYears: 10,
      skillLevels: [
        SkillLevel.beginner,
        SkillLevel.intermediate,
        SkillLevel.advanced
      ],
      languages: ['Hindi', 'English'],
      coachingTypes: [
        CoachingType.oneToOne,
        CoachingType.group,
        CoachingType.online
      ],
      rating: 4.9,
      reviewCount: 98,
      verificationStatus: VerificationStatus.verified,
      city: 'Jaipur',
      state: 'Rajasthan',
      latitude: 26.9078,
      longitude: 75.8056,
      serviceAreas: ['C-Scheme', 'Raja Park', 'Bapu Nagar'],
      qualifications: const [
        CoachQualification(
          id: 'q_2_1',
          coachId: 'coach_2',
          title: 'Certified Badminton Performance Coach',
          issuer: 'Asian Badminton Training Academy',
          year: 2016,
          verificationStatus: VerificationStatus.verified,
        ),
      ],
      experiences: const [
        CoachExperience(
          id: 'exp_2_1',
          coachId: 'coach_2',
          organization: 'Smash Badminton Club',
          role: 'Head Coach',
          startDate: '2018',
          endDate: 'Present',
          description: 'Training junior district champion squad.',
        ),
      ],
      academyAssociations: const [
        CoachAcademyAssociation(
          id: 'assoc_2_1',
          coachId: 'coach_2',
          academyId: 'academy_2',
          academyName: 'Smash Indoor Badminton Academy',
          role: 'Head Coach',
          status: VerificationStatus.verified,
          startDate: '2018',
          isVerified: true,
        ),
      ],
      pricingPlans: const [
        CoachPricingPlan(
          id: 'plan_2_1',
          coachId: 'coach_2',
          coachingType: CoachingType.oneToOne,
          durationInMinutes: 60,
          priceInPaise: 70000, // ₹700
          description: '1-on-1 court footwork & stroke precision.',
        ),
        CoachPricingPlan(
          id: 'plan_2_2',
          coachId: 'coach_2',
          coachingType: CoachingType.online,
          durationInMinutes: 45,
          priceInPaise: 40000, // ₹400
          description: 'Video analysis & fitness workout routine.',
        ),
      ],
      verifications: const [
        CoachVerification(
          coachId: 'coach_2',
          verificationType: VerificationType.identity,
          status: VerificationStatus.verified,
          verificationReference: 'REF-ID-8812',
        ),
      ],
      startingPriceInPaise: 40000,
      createdAt: DateTime.now().subtract(const Duration(days: 150)),
      updatedAt: DateTime.now(),
    );

    // Coach 3: Ananya Deshmukh (Tennis Coach)
    final coach3 = Coach(
      id: 'coach_3',
      name: 'Ananya Deshmukh',
      profileImage:
          'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=800&q=80',
      bio:
          'Certified ITF Tennis Coach with 6 years experience training tournament players in forehand topspin, serve mechanics, and match strategy.',
      coachingPhilosophy:
          'Consistency creates pressure. Build heavy topspin and unshakeable stamina.',
      sports: ['tennis'],
      specializations: [
        'Topspin Forehand',
        'First Serve Power',
        'Baseline Rally Control'
      ],
      experienceYears: 6,
      skillLevels: [
        SkillLevel.beginner,
        SkillLevel.intermediate,
        SkillLevel.advanced
      ],
      languages: ['English', 'Hindi', 'Marathi'],
      coachingTypes: [
        CoachingType.oneToOne,
        CoachingType.group,
        CoachingType.academy
      ],
      rating: 4.7,
      reviewCount: 64,
      verificationStatus: VerificationStatus.verified,
      city: 'Delhi',
      state: 'Delhi',
      latitude: 28.5244,
      longitude: 77.1588,
      serviceAreas: ['Vasant Kunj', 'Saket', 'Hauz Khas'],
      qualifications: const [
        CoachQualification(
          id: 'q_3_1',
          coachId: 'coach_3',
          title: 'ITF Level 1 Tennis Coaching Certificate',
          issuer: 'International Tennis Training Board',
          year: 2019,
          verificationStatus: VerificationStatus.verified,
        ),
      ],
      experiences: const [
        CoachExperience(
          id: 'exp_3_1',
          coachId: 'coach_3',
          organization: 'Capital Sports Hub Academy',
          role: 'Senior Tennis Pro',
          startDate: '2020',
          endDate: 'Present',
          description: 'Managing junior development programs.',
        ),
      ],
      academyAssociations: const [
        CoachAcademyAssociation(
          id: 'assoc_3_1',
          coachId: 'coach_3',
          academyId: 'academy_3',
          academyName: 'Capital Tennis Academy',
          role: 'Senior Pro',
          status: VerificationStatus.verified,
          startDate: '2020',
          isVerified: true,
        ),
      ],
      pricingPlans: const [
        CoachPricingPlan(
          id: 'plan_3_1',
          coachId: 'coach_3',
          coachingType: CoachingType.oneToOne,
          durationInMinutes: 60,
          priceInPaise: 90000, // ₹900
          description: '1-on-1 synthetic/clay court tennis lesson.',
        ),
        CoachPricingPlan(
          id: 'plan_3_2',
          coachId: 'coach_3',
          coachingType: CoachingType.group,
          durationInMinutes: 90,
          priceInPaise: 50000, // ₹500
          description: 'Group drill & rally practice session.',
        ),
      ],
      verifications: const [
        CoachVerification(
          coachId: 'coach_3',
          verificationType: VerificationType.identity,
          status: VerificationStatus.verified,
          verificationReference: 'REF-ID-3391',
        ),
      ],
      startingPriceInPaise: 50000,
      createdAt: DateTime.now().subtract(const Duration(days: 120)),
      updatedAt: DateTime.now(),
    );

    // Coach 4: Priya Nair (Football Coach)
    final coach4 = Coach(
      id: 'coach_4',
      name: 'Priya Nair',
      profileImage:
          'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=800&q=80',
      bio:
          'UEFA-B licensed football tactical coach specializing in youth academy development, midfield positioning, and high-intensity pressing.',
      coachingPhilosophy:
          'Smart positioning reduces physical stress. Think fast, play faster.',
      sports: ['football'],
      specializations: [
        'Midfield Tactical Vision',
        'First Touch & Passing',
        'Pressing Traps'
      ],
      experienceYears: 5,
      skillLevels: [
        SkillLevel.beginner,
        SkillLevel.intermediate,
        SkillLevel.advanced
      ],
      languages: ['English', 'Hindi', 'Malayalam'],
      coachingTypes: [
        CoachingType.group,
        CoachingType.academy,
        CoachingType.online
      ],
      rating: 4.8,
      reviewCount: 45,
      verificationStatus: VerificationStatus.verified,
      city: 'Bengaluru',
      state: 'Karnataka',
      latitude: 12.9352,
      longitude: 77.6245,
      serviceAreas: ['Koramangala', 'Indiranagar', 'HSR Layout'],
      qualifications: const [
        CoachQualification(
          id: 'q_4_1',
          coachId: 'coach_4',
          title: 'Grassroots Football Coaching License',
          issuer: 'Asian Football Confederation',
          year: 2020,
          verificationStatus: VerificationStatus.verified,
        ),
      ],
      experiences: const [
        CoachExperience(
          id: 'exp_4_1',
          coachId: 'coach_4',
          organization: 'Bengaluru Youth FC',
          role: 'U-17 Head Coach',
          startDate: '2021',
          endDate: 'Present',
          description: 'Tactical instruction and squad management.',
        ),
      ],
      academyAssociations: const [
        CoachAcademyAssociation(
          id: 'assoc_4_1',
          coachId: 'coach_4',
          academyId: 'academy_4',
          academyName: 'Bengaluru Athletics FC Academy',
          role: 'Midfield Specialist',
          status: VerificationStatus.verified,
          startDate: '2021',
          isVerified: true,
        ),
      ],
      pricingPlans: const [
        CoachPricingPlan(
          id: 'plan_4_1',
          coachId: 'coach_4',
          coachingType: CoachingType.group,
          durationInMinutes: 90,
          priceInPaise: 60000, // ₹600
          description: 'Small group tactical drill & possession game.',
        ),
      ],
      verifications: const [
        CoachVerification(
          coachId: 'coach_4',
          verificationType: VerificationType.identity,
          status: VerificationStatus.verified,
          verificationReference: 'REF-ID-7721',
        ),
      ],
      startingPriceInPaise: 60000,
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
      updatedAt: DateTime.now(),
    );

    _coaches.addAll([coach1, coach2, coach3, coach4]);

    // Demo Reviews
    _reviews['coach_1'] = [
      CoachReview(
        id: 'rev_1_1',
        coachId: 'coach_1',
        userId: 'user_101',
        userName: 'Aman Verma',
        rating: 5.0,
        comment:
            'Coach Rahul identified a flaw in my high-elbow grip within 10 minutes! My pull shots have dramatically improved.',
        createdAt: DateTime(2026, 8, 15),
        isVerifiedBooking: true,
      ),
      CoachReview(
        id: 'rev_1_2',
        coachId: 'coach_1',
        userId: 'user_102',
        userName: 'Karan Patel',
        rating: 4.5,
        comment:
            'Excellent video feedback after our net session. Very patient teacher.',
        createdAt: DateTime(2026, 8, 10),
        isVerifiedBooking: true,
      ),
    ];

    _reviews['coach_2'] = [
      CoachReview(
        id: 'rev_2_1',
        coachId: 'coach_2',
        userId: 'user_103',
        userName: 'Sneha Rao',
        rating: 5.0,
        comment:
            'Vikram sir footwork drills are unmatched. Increased my speed on court significantly!',
        createdAt: DateTime(2026, 8, 18),
        isVerifiedBooking: true,
      ),
    ];
  }

  // API implementations
  List<Coach> getCoaches() => List.unmodifiable(_coaches);

  Coach? getCoachById(String id) {
    try {
      return _coaches.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  List<CoachReview> getCoachReviews(String coachId) {
    return _reviews[coachId] ?? [];
  }

  List<TimeSlot> getCoachAvailability(
      String coachId, String date, CoachingType type) {
    final key = '${coachId}_$date';
    if (_availability.containsKey(key)) {
      return _availability[key]!;
    }

    // Generate standard hourly slots for demo date
    final generatedSlots = [
      const TimeSlot(
        id: 'c_slot_1',
        resourceId: 'coach_res',
        startTime: '06:00 AM',
        endTime: '07:00 AM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_2',
        resourceId: 'coach_res',
        startTime: '07:00 AM',
        endTime: '08:00 AM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_3',
        resourceId: 'coach_res',
        startTime: '08:00 AM',
        endTime: '09:00 AM',
        status: SlotStatus.booked,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_4',
        resourceId: 'coach_res',
        startTime: '05:00 PM',
        endTime: '06:00 PM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_5',
        resourceId: 'coach_res',
        startTime: '06:00 PM',
        endTime: '07:00 PM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_6',
        resourceId: 'coach_res',
        startTime: '07:00 PM',
        endTime: '08:00 PM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
    ];

    _availability[key] = generatedSlots;
    return generatedSlots;
  }

  CoachSlotReservation reserveCoachSlot({
    required String coachId,
    required String userId,
    required String date,
    required String startTime,
    required String endTime,
  }) {
    final reservation = CoachSlotReservation(
      id: 'c_res_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      coachId: coachId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
      status: ReservationStatus.reserved,
    );

    _reservations.add(reservation);
    return reservation;
  }

  CoachBooking createCoachBooking(CoachBooking booking) {
    _bookings.add(booking);

    // Update slot status to booked
    final key = '${booking.coachId}_${booking.date}';
    if (_availability.containsKey(key)) {
      _availability[key] = _availability[key]!.map((s) {
        if (s.startTime == booking.startTime) {
          return s.copyWith(status: SlotStatus.booked);
        }
        return s;
      }).toList();
    }

    return booking;
  }

  List<CoachBooking> getMyCoachBookings(String userId) {
    return _bookings
        .where((b) => b.userId == userId || userId == 'current_user')
        .toList();
  }

  CoachBooking? getCoachBookingById(String bookingId) {
    try {
      return _bookings.firstWhere((b) => b.id == bookingId);
    } catch (_) {
      return null;
    }
  }

  bool cancelCoachBooking(String bookingId) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] =
          _bookings[index].copyWith(status: CoachBookingStatus.cancelled);
      return true;
    }
    return false;
  }

  bool reportCoach(CoachReport report) {
    _reports.add(report);
    return true;
  }
}
