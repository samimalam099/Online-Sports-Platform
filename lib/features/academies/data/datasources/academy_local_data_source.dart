import '../models/academy_model.dart';

abstract class AcademyLocalDataSource {
  Future<List<AcademyModel>> getAllAcademies();
  Future<AcademyModel?> getAcademyById(String id);
}

class AcademyLocalDataSourceImpl implements AcademyLocalDataSource {
  static const List<AcademyModel> _academies = [
    AcademyModel(
      id: 'demo_academy_cricket_1',
      name: 'Demo Royal Cricket Academy',
      description:
          'Premier cricket training academy featuring professional turf pitches, video analysis tools, and NIS certified coaches.',
      coverImage: 'assets/images/cricket_academy.jpg',
      gallery: [
        'assets/images/cricket_1.jpg',
        'assets/images/cricket_2.jpg',
      ],
      isVerified: true,
      rating: 4.8,
      reviewCount: 126,
      address: 'Plot 45, Vaishali Nagar, Near National Stadium',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      latitude: 26.9150,
      longitude: 75.7900,
      sports: ['Cricket'],
      facilities: [
        {
          'id': 'f1',
          'name': 'Turf Nets',
          'iconName': 'sports_cricket',
          'category': 'Training'
        },
        {
          'id': 'f2',
          'name': 'Parking',
          'iconName': 'local_parking',
          'category': 'Comfort'
        },
        {
          'id': 'f3',
          'name': 'Changing Room',
          'iconName': 'check_room',
          'category': 'Comfort'
        },
        {
          'id': 'f4',
          'name': 'Floodlights',
          'iconName': 'lightbulb',
          'category': 'Basic'
        },
      ],
      coachNames: ['Rahul Sharma (Ex-State)', 'Vikram Singh (Head Coach)'],
      batches: [
        {
          'id': 'b1',
          'sportName': 'Cricket',
          'name': 'Cricket Beginner Morning Batch',
          'level': 'Beginner',
          'days': ['Mon', 'Wed', 'Fri'],
          'startTime': '6:00 AM',
          'endTime': '7:30 AM',
          'capacity': 20,
          'availableSeats': 12,
          'price': 2000.0,
          'pricePeriod': 'month',
          'coachName': 'Rahul Sharma',
        },
        {
          'id': 'b2',
          'sportName': 'Cricket',
          'name': 'Cricket Intermediate Evening Batch',
          'level': 'Intermediate',
          'days': ['Tue', 'Thu', 'Sat'],
          'startTime': '5:00 PM',
          'endTime': '6:30 PM',
          'capacity': 15,
          'availableSeats': 5,
          'price': 2500.0,
          'pricePeriod': 'month',
          'coachName': 'Vikram Singh',
        },
      ],
      pricingPlans: [
        {
          'id': 'p1',
          'name': 'Monthly Membership',
          'duration': '1 Month',
          'price': 2000.0,
          'description': 'Regular training 3 days a week',
          'benefits': [
            'Access to nets',
            'Coach guidance',
            'Weekly match practice'
          ],
        },
        {
          'id': 'p2',
          'name': 'Quarterly Package',
          'duration': '3 Months',
          'price': 5400.0,
          'description': '10% discount on quarterly commitment',
          'benefits': [
            'Free jersey kit',
            'Video analysis session',
            'Tournament entry preference'
          ],
        },
      ],
      operatingHours: [
        {
          'day': 'Monday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Tuesday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Wednesday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Thursday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Friday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Saturday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Sunday',
          'openingTime': '7:00 AM',
          'closingTime': '1:00 PM',
          'isClosed': false
        },
      ],
      reviews: [
        {
          'id': 'r1',
          'userId': 'u101',
          'userName': 'Aman Verma',
          'rating': 5.0,
          'comment':
              'Top notch nets and excellent guidance by Rahul Sir. Highly recommended!',
          'isVerifiedBooking': true,
        },
        {
          'id': 'r2',
          'userId': 'u102',
          'userName': 'Priya Nair',
          'rating': 4.5,
          'comment':
              'Great environment for youngsters to learn disciplined cricket.',
          'isVerifiedBooking': true,
        },
      ],
      contactPhone: '+91 98765 43210',
      contactEmail: 'contact@demoroyalcricket.com',
      website: 'https://demoroyalcricket.com',
      establishedYear: 2016,
      startingPrice: 2000.0,
    ),
    AcademyModel(
      id: 'demo_academy_badminton_1',
      name: 'Demo Champions Badminton Centre',
      description:
          'Synthetic BWF-standard indoor courts with climate control, pro shop, and certified trainers.',
      coverImage: 'assets/images/badminton_academy.jpg',
      gallery: [],
      isVerified: true,
      rating: 4.7,
      reviewCount: 94,
      address: 'Sector 4, Mansarovar Main Road',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      latitude: 26.8900,
      longitude: 75.7600,
      sports: ['Badminton', 'Table Tennis'],
      facilities: [
        {
          'id': 'f1',
          'name': 'Wooden & Synthetic Courts',
          'iconName': 'sports_tennis',
          'category': 'Training'
        },
        {
          'id': 'f2',
          'name': 'Air Conditioned',
          'iconName': 'ac_unit',
          'category': 'Comfort'
        },
        {
          'id': 'f3',
          'name': 'Pro Shop',
          'iconName': 'shopping_bag',
          'category': 'Basic'
        },
      ],
      coachNames: ['Deepak Kumar (BWF Level 2)', 'Sneha Gupta'],
      batches: [
        {
          'id': 'b1',
          'sportName': 'Badminton',
          'name': 'Badminton Junior Morning Batch',
          'level': 'Beginner',
          'days': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          'startTime': '6:30 AM',
          'endTime': '8:00 AM',
          'capacity': 16,
          'availableSeats': 8,
          'price': 1800.0,
          'pricePeriod': 'month',
          'coachName': 'Deepak Kumar',
        },
      ],
      pricingPlans: [
        {
          'id': 'p1',
          'name': 'Monthly Pass',
          'duration': '1 Month',
          'price': 1800.0,
          'description': 'Daily morning practice sessions',
          'benefits': [
            'Court reservation discount',
            'Free feather shuttlecock box'
          ],
        },
      ],
      operatingHours: [
        {
          'day': 'Monday',
          'openingTime': '6:00 AM',
          'closingTime': '9:30 PM',
          'isClosed': false
        },
        {
          'day': 'Tuesday',
          'openingTime': '6:00 AM',
          'closingTime': '9:30 PM',
          'isClosed': false
        },
        {
          'day': 'Wednesday',
          'openingTime': '6:00 AM',
          'closingTime': '9:30 PM',
          'isClosed': false
        },
        {
          'day': 'Thursday',
          'openingTime': '6:00 AM',
          'closingTime': '9:30 PM',
          'isClosed': false
        },
        {
          'day': 'Friday',
          'openingTime': '6:00 AM',
          'closingTime': '9:30 PM',
          'isClosed': false
        },
        {
          'day': 'Saturday',
          'openingTime': '6:00 AM',
          'closingTime': '9:30 PM',
          'isClosed': false
        },
        {
          'day': 'Sunday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
      ],
      reviews: [
        {
          'id': 'r1',
          'userId': 'u103',
          'userName': 'Karan Mehta',
          'rating': 4.7,
          'comment':
              'Best synthetic courts in Jaipur. Very clean and well maintained.',
          'isVerifiedBooking': true,
        },
      ],
      contactPhone: '+91 98765 11223',
      contactEmail: 'info@demochampions.com',
      website: 'https://demochampions.com',
      establishedYear: 2019,
      startingPrice: 1800.0,
    ),
    AcademyModel(
      id: 'demo_academy_tennis_1',
      name: 'Demo Grand Slam Tennis Academy',
      description:
          'Clay and hard tennis courts with ITF certified coaching staff and fitness training drills.',
      coverImage: 'assets/images/tennis_academy.jpg',
      gallery: [],
      isVerified: true,
      rating: 4.9,
      reviewCount: 158,
      address: 'Malviya Nagar Sports Enclave',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      latitude: 26.9100,
      longitude: 75.8000,
      sports: ['Tennis', 'Pickleball'],
      facilities: [
        {
          'id': 'f1',
          'name': 'Clay & Hard Courts',
          'iconName': 'sports_tennis',
          'category': 'Training'
        },
        {
          'id': 'f2',
          'name': 'Ball Machine',
          'iconName': 'precision_manufacturing',
          'category': 'Training'
        },
        {
          'id': 'f3',
          'name': 'Gym & Fitness Hub',
          'iconName': 'fitness_center',
          'category': 'Comfort'
        },
      ],
      coachNames: ['Rohan Bopanna Academy Partner Coach', 'Anita Sharma'],
      batches: [
        {
          'id': 'b1',
          'sportName': 'Tennis',
          'name': 'Tennis High Performance Evening',
          'level': 'Advanced',
          'days': ['Mon', 'Wed', 'Fri'],
          'startTime': '5:30 PM',
          'endTime': '7:00 PM',
          'capacity': 10,
          'availableSeats': 3,
          'price': 3500.0,
          'pricePeriod': 'month',
          'coachName': 'Anita Sharma',
        },
      ],
      pricingPlans: [
        {
          'id': 'p1',
          'name': 'Pro Coaching Monthly',
          'duration': '1 Month',
          'price': 3500.0,
          'description': 'Advanced drills and physical conditioning',
          'benefits': ['1-on-1 strategy sessions', 'Tournament tracking'],
        },
      ],
      operatingHours: [
        {
          'day': 'Monday',
          'openingTime': '6:00 AM',
          'closingTime': '8:30 PM',
          'isClosed': false
        },
        {
          'day': 'Tuesday',
          'openingTime': '6:00 AM',
          'closingTime': '8:30 PM',
          'isClosed': false
        },
        {
          'day': 'Wednesday',
          'openingTime': '6:00 AM',
          'closingTime': '8:30 PM',
          'isClosed': false
        },
        {
          'day': 'Thursday',
          'openingTime': '6:00 AM',
          'closingTime': '8:30 PM',
          'isClosed': false
        },
        {
          'day': 'Friday',
          'openingTime': '6:00 AM',
          'closingTime': '8:30 PM',
          'isClosed': false
        },
        {
          'day': 'Saturday',
          'openingTime': '6:00 AM',
          'closingTime': '8:30 PM',
          'isClosed': false
        },
        {
          'day': 'Sunday',
          'openingTime': '6:00 AM',
          'closingTime': '12:00 PM',
          'isClosed': false
        },
      ],
      reviews: [
        {
          'id': 'r1',
          'userId': 'u104',
          'userName': 'Siddharth Roy',
          'rating': 5.0,
          'comment':
              'Outstanding tennis coaching! The clay courts are top class.',
          'isVerifiedBooking': true,
        },
      ],
      contactPhone: '+91 98765 99887',
      contactEmail: 'support@demograndslam.com',
      website: 'https://demograndslam.com',
      establishedYear: 2015,
      startingPrice: 3500.0,
    ),
    AcademyModel(
      id: 'demo_academy_football_1',
      name: 'Demo Strikers Football School',
      description:
          'FIFA-certified artificial turf field with tactical European coaching methodology.',
      coverImage: 'assets/images/football_academy.jpg',
      gallery: [],
      isVerified: true,
      rating: 4.6,
      reviewCount: 82,
      address: 'Raja Park Sports Ground, Block C',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      latitude: 26.9300,
      longitude: 75.8100,
      sports: ['Football'],
      facilities: [
        {
          'id': 'f1',
          'name': 'FIFA Turf Pitch',
          'iconName': 'sports_soccer',
          'category': 'Training'
        },
        {
          'id': 'f2',
          'name': 'Medical Room',
          'iconName': 'local_hospital',
          'category': 'Safety'
        },
      ],
      coachNames: ['Coach Carlos (AIFF Licensed)'],
      batches: [
        {
          'id': 'b1',
          'sportName': 'Football',
          'name': 'Youth Development Squad',
          'level': 'Beginner',
          'days': ['Tue', 'Thu', 'Sat'],
          'startTime': '4:30 PM',
          'endTime': '6:00 PM',
          'capacity': 25,
          'availableSeats': 14,
          'price': 2200.0,
          'pricePeriod': 'month',
          'coachName': 'Coach Carlos',
        },
      ],
      pricingPlans: [
        {
          'id': 'p1',
          'name': 'Standard Football Monthly',
          'duration': '1 Month',
          'price': 2200.0,
          'description': 'Tactical & positional training',
          'benefits': [
            'Training kit included',
            'Friendly weekend league matches'
          ],
        },
      ],
      operatingHours: [
        {
          'day': 'Monday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Tuesday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Wednesday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Thursday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Friday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Saturday',
          'openingTime': '6:00 AM',
          'closingTime': '8:00 PM',
          'isClosed': false
        },
        {
          'day': 'Sunday',
          'openingTime': '6:00 AM',
          'closingTime': '1:00 PM',
          'isClosed': false
        },
      ],
      reviews: [
        {
          'id': 'r1',
          'userId': 'u105',
          'userName': 'Rohan Das',
          'rating': 4.6,
          'comment': 'Awesome turf and great drills by Coach Carlos.',
          'isVerifiedBooking': true,
        },
      ],
      contactPhone: '+91 98765 44332',
      contactEmail: 'info@demostrikers.com',
      website: 'https://demostrikers.com',
      establishedYear: 2020,
      startingPrice: 2200.0,
    ),
  ];

  @override
  Future<List<AcademyModel>> getAllAcademies() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _academies;
  }

  @override
  Future<AcademyModel?> getAcademyById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return _academies.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}
