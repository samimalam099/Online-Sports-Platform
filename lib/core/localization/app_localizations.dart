import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('hi'),
    Locale('en', 'IN'), // Hinglish
    Locale('mr'),
    Locale('bn'),
    Locale('gu'),
    Locale('ta'),
    Locale('te'),
    Locale('pa'),
    Locale('es'),
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    // 1. English
    'en': {
      // Navigation & Core
      'app_name': 'PlayXera',
      'home': 'Home',
      'explore': 'Explore',
      'book': 'Book',
      'matches': 'Matches',
      'grounds': 'Grounds',
      'academies': 'Academies',
      'coaches': 'Coaches',
      'tournaments': 'Tournaments',
      'profile': 'Profile',
      'settings': 'Settings',

      // Settings Screen
      'settings_title': 'Settings & Preferences',
      'user_greeting': 'Playxera User',
      'legal_policies_header': 'LEGAL & POLICIES',
      'legal_policy_center': 'Legal & Policy Center',
      'legal_policy_sub': 'Review all user, booking, organizer & refund policies',
      'refund_policy': 'Refund & Cancellation Policy',
      'refund_policy_sub': 'Time-based refund schedule & dispute rules',
      'terms_conditions': 'Terms & Conditions',
      'terms_conditions_sub': 'User service agreement, liability, and operations',
      'privacy_policy': 'Privacy Policy & Consent',
      'privacy_policy_sub': 'Data governance, DPDP compliance, and safeguards',
      'booking_policy': 'Ground & Booking Policy',
      'booking_policy_sub': 'Reservation holds, slot timing, and rules',

      'preferences_header': 'PREFERENCES & NOTIFICATIONS',
      'notification_prefs': 'Notification Preferences',
      'notification_prefs_sub': 'Match updates, booking alerts, and promo reminders',
      'language_option': 'Language / भाषा',
      'language_option_sub': 'Choose preferred app language & interface',

      'support_header': 'SUPPORT & DISPUTE REVIEW',
      'customer_support': 'Customer Support & Grievance',
      'customer_support_sub': 'Reach out for inquiries or grievance redressal',

      'account_header': 'ACCOUNT & SECURITY',
      'logout': 'Log Out',
      'logout_sub': 'Securely sign out of your PlayXera account',
      'logout_confirm': 'Are you sure you want to log out?',
      'cancel': 'Cancel',

      // Language Selection Modal
      'select_language': 'Select Language',
      'select_language_sub': 'Choose your preferred language for the interface',
      'search_language': 'Search language...',
      'language_changed_toast': 'Language changed successfully to',
      'save_language': 'Apply Language',

      // Matches & Sports
      'matches_fixtures': 'Matches & Fixtures',
      'all_matches': 'All Matches',
      'live': 'Live',
      'upcoming': 'Upcoming',
      'completed': 'Completed',
      'nearby': 'Nearby',
      'all_india': 'All India',
      'search_matches_hint': 'Search by team, tournament or venue...',
      'no_matches_found': 'No matches found',
      'reset_filters': 'Reset Filters',
      'view_scorecard': 'View Scorecard',
      'batting': 'Batting',
      'yet_to_bat': 'Yet to bat',

      // Common Actions
      'next': 'Next',
      'get_started': 'Get Started',
      'save': 'Save',
      'done': 'Done',
      'retry': 'Retry',
      'submit': 'Submit',
      'search': 'Search',
      'loading': 'Loading...',

      // Home Screen
      'search_home_hint': 'Search sports, academies, coaches, grounds...',
      'recommended_for_you': 'RECOMMENDED FOR YOU',
      'ready_next_game': 'Ready for your next game?',
      'book_ground': 'Book Ground',
      'explore_academy': 'Explore Academy',
      'quick_actions': 'Quick Actions',
      'book_train': 'BOOK & TRAIN',
      'compete_shop': 'COMPETE & SHOP',
      'community_ai': 'COMMUNITY & AI',
      'ground': 'Ground',
      'academy': 'Academy',
      'coach': 'Coach',
      'book_slot': 'Book Slot',
      'join_batch': 'Join Batch',
      'coach_sessions': '1-on-1 Sessions',
      'featured_venues': 'Featured Venues',
      'live_matches': 'Live Matches',
      'view_all': 'View All',

      // Matches Screen
      'matches_title': 'Matches',
      'nearby_games': 'Games in & around',
      'all_india_tournaments': 'All tournaments across India',

      // Grounds Screen
      'find_grounds': 'Find Grounds & Courts',
      'search_grounds_hint': 'Search ground, court or sport',
      'my_bookings': 'My Bookings',

      // Profile Screen
      'my_profile': 'Sports Profile',
      'edit_profile': 'Edit Profile',
      'my_stats': 'My Stats',
      'my_achievements': 'My Achievements',

      // Organizer & Partner Dashboards
      'organizer_hub': 'Organizer Hub',
      'ground_academies_hub': 'Ground & Academies',
      'dashboard': 'Dashboard',
      'my_events': 'My Events',
      'create_event': 'Create Event',
      'teams': 'Teams',
      'team_approvals': 'Team Approvals',
      'players': 'Players',
      'fixtures': 'Fixtures',
      'results': 'Results',
      'rules': 'Rules & Regulations',
      'wallet': 'Wallet & Payouts',
      'notifications': 'Notifications',
    },

    // 2. Hindi (हिन्दी)
    'hi': {
      // Navigation & Core
      'app_name': 'PlayXera',
      'home': 'होम',
      'explore': 'एक्सप्लोर',
      'book': 'बुकिंग',
      'matches': 'मैचेस',
      'grounds': 'मैदान/ग्राउंड्स',
      'academies': 'अकादमियां',
      'coaches': 'कोचेस',
      'tournaments': 'टूर्नामेंट्स',
      'profile': 'प्रोफाइल',
      'settings': 'सेटिंग्स',

      // Settings Screen
      'settings_title': 'सेटिंग्स और प्राथमिकताएं',
      'user_greeting': 'प्लेक्सेरा यूजर',
      'legal_policies_header': 'कानूनी और नीतियां',
      'legal_policy_center': 'लीगल और पॉलिसी सेंटर',
      'legal_policy_sub': 'सभी यूजर, बुकिंग, आयोजक और रिफंड नीतियां देखें',
      'refund_policy': 'रिफंड और रद्दीकरण नीति',
      'refund_policy_sub': 'समय-आधारित रिफंड नियम और विवाद समाधान',
      'terms_conditions': 'नियम और शर्तें',
      'terms_conditions_sub': 'सेवा समझौता और प्लेटफॉर्म नियम',
      'privacy_policy': 'गोपनीयता नीति',
      'privacy_policy_sub': 'डेटा सुरक्षा और डीपीएनपी अनुपालन',
      'booking_policy': 'ग्राउंड और स्लॉट बुकिंग नीति',
      'booking_policy_sub': 'आरक्षण समय, चेक-इन और नियम',

      'preferences_header': 'प्राथमिकताएं और नोटिफिकेशन',
      'notification_prefs': 'सूचना प्राथमिकताएं',
      'notification_prefs_sub': 'मैच अपडेट, बुकिंग अलर्ट और रिमाइंडर्स',
      'language_option': 'भाषा / Language',
      'language_option_sub': 'अपनी पसंदीदा ऐप भाषा चुनें',

      'support_header': 'सहायता और शिकायत निवारण',
      'customer_support': 'ग्राहक सहायता और शिकायत',
      'customer_support_sub': 'सहायता या शिकायत समाधान के लिए संपर्क करें',

      'account_header': 'खाता और सुरक्षा',
      'logout': 'लॉग आउट',
      'logout_sub': 'अपने प्लेक्सेरा खाते से सुरक्षित रूप से बाहर निकलें',
      'logout_confirm': 'क्या आप वाकई लॉग आउट करना चाहते हैं?',
      'cancel': 'रद्द करें',

      // Language Selection Modal
      'select_language': 'भाषा चुनें',
      'select_language_sub': 'ऐप इंटरफेस के लिए अपनी भाषा चुनें',
      'search_language': 'भाषा खोजें...',
      'language_changed_toast': 'भाषा सफलतापूर्वक बदल दी गई:',
      'save_language': 'भाषा लागू करें',

      // Matches & Sports
      'matches_fixtures': 'मैचेस और फिक्स्चर',
      'all_matches': 'सभी मैचेस',
      'live': 'लाइव',
      'upcoming': 'आगामी',
      'completed': 'समाप्त',
      'nearby': 'आस-पास',
      'all_india': 'पूरे भारत में',
      'search_matches_hint': 'टीम, टूर्नामेंट या मैदान खोजें...',
      'no_matches_found': 'कोई मैच नहीं मिला',
      'reset_filters': 'फ़िल्टर हटाएं',
      'view_scorecard': 'स्कोरकार्ड देखें',
      'batting': 'बल्लेबाजी',
      'yet_to_bat': 'अभी बैटिंग बाकी है',

      // Common Actions
      'next': 'आगे बढ़ें',
      'get_started': 'शुरू करें',
      'save': 'सहेजें',
      'done': 'पूर्ण',
      'retry': 'पुनः प्रयास करें',
      'submit': 'जमा करें',
      'search': 'खोजें',
      'loading': 'लोड हो रहा है...',

      // Home Screen
      'search_home_hint': 'खेल, मैदान, कोच, अकादमी खोजें...',
      'recommended_for_you': 'आपके लिए खास',
      'ready_next_game': 'अगले खेल के लिए तैयार हैं?',
      'book_ground': 'ग्राउंड बुक करें',
      'explore_academy': 'अकादमी देखें',
      'quick_actions': 'त्वरित सेवाएं',
      'book_train': 'बुकिंग और ट्रेनिंग',
      'compete_shop': 'प्रतियोगिता और खरीदारी',
      'community_ai': 'कम्युनिटी और एआई',
      'ground': 'मैदान',
      'academy': 'अकादमी',
      'coach': 'कोच',
      'book_slot': 'स्लॉट बुक करें',
      'join_batch': 'बैच जॉइन करें',
      'coach_sessions': '1-on-1 कोच सेशन',
      'featured_venues': 'प्रमुख खेल मैदान',
      'live_matches': 'लाइव मैचेस',
      'view_all': 'सभी देखें',

      // Matches Screen
      'matches_title': 'मैचेस',
      'nearby_games': 'आसपास के खेल',
      'all_india_tournaments': 'पूरे भारत के टूर्नामेंट्स',

      // Grounds Screen
      'find_grounds': 'मैदान और कोर्ट खोजें',
      'search_grounds_hint': 'ग्राउंड, कोर्ट या खेल खोजें',
      'my_bookings': 'मेरी बुकिंग्स',

      // Profile Screen
      'my_profile': 'खिलाड़ी प्रोफाइल',
      'edit_profile': 'प्रोफाइल एडिट करें',
      'my_stats': 'मेरे आंकड़े',
      'my_achievements': 'मेरी उपलब्धियां',

      // Organizer & Partner Dashboards
      'organizer_hub': 'आयोजक हब',
      'ground_academies_hub': 'ग्राउंड और अकादमियां',
      'dashboard': 'डैशबोर्ड',
      'my_events': 'मेरे इवेंट्स',
      'create_event': 'इवेंट बनाएं',
      'teams': 'टीमें',
      'team_approvals': 'टीम अप्रूवल',
      'players': 'खिलाड़ी',
      'fixtures': 'फिक्स्चर्स',
      'results': 'परिणाम',
      'rules': 'नियम और शर्तें',
      'wallet': 'वॉलेट और भुगतान',
      'notifications': 'सूचनाएं',
    },

    // 3. Hinglish
    'hinglish': {
      'app_name': 'PlayXera',
      'home': 'Home',
      'explore': 'Explore',
      'book': 'Book',
      'matches': 'Matches',
      'grounds': 'Grounds',
      'academies': 'Academies',
      'coaches': 'Coaches',
      'tournaments': 'Tournaments',
      'profile': 'Profile',
      'settings': 'Settings',

      'settings_title': 'Settings aur Preferences',
      'user_greeting': 'Playxera User',
      'legal_policies_header': 'LEGAL AUR POLICIES',
      'legal_policy_center': 'Legal aur Policy Center',
      'legal_policy_sub': 'Saari booking, refund aur app policies check karein',
      'refund_policy': 'Refund aur Cancellation Policy',
      'refund_policy_sub': 'Time-based refund schedule aur rules',
      'terms_conditions': 'Terms aur Conditions',
      'terms_conditions_sub': 'Platform rules aur agreements',
      'privacy_policy': 'Privacy Policy aur Data Safety',
      'privacy_policy_sub': 'Aapka data secure aur safe hai',
      'booking_policy': 'Ground Booking Policy',
      'booking_policy_sub': 'Slot timing, check-in aur ground rules',

      'preferences_header': 'PREFERENCES AUR NOTIFICATIONS',
      'notification_prefs': 'Notification Preferences',
      'notification_prefs_sub': 'Match updates aur booking reminders',
      'language_option': 'Language / Bhasha',
      'language_option_sub': 'Apni pasandida bhasha choose karein',

      'support_header': 'SUPPORT AUR HELP',
      'customer_support': 'Customer Support aur Help',
      'customer_support_sub': 'Kisi bhi dikkat ke liye help team se baat karein',

      'account_header': 'ACCOUNT AUR SECURITY',
      'logout': 'Log Out Karein',
      'logout_sub': 'PlayXera account se safely sign out karein',
      'logout_confirm': 'Kya aap sach me log out karna chahte hain?',
      'cancel': 'Cancel',

      'select_language': 'Language Select Karein',
      'select_language_sub': 'App ke liye apni preferred language choose karein',
      'search_language': 'Language search karein...',
      'language_changed_toast': 'Language successfully change ho gayi:',
      'save_language': 'Apply Karein',

      'matches_fixtures': 'Matches aur Fixtures',
      'all_matches': 'Sabhi Matches',
      'live': 'Live',
      'upcoming': 'Upcoming',
      'completed': 'Completed',
      'nearby': 'Paas me',
      'all_india': 'All India',
      'search_matches_hint': 'Team, tournament ya ground search karein...',
      'no_matches_found': 'Koi match nahi mila',
      'reset_filters': 'Filters Clear Karein',
      'view_scorecard': 'Scorecard Dekhein',
      'batting': 'Batting',
      'yet_to_bat': 'Batting baaki hai',

      'next': 'Next',
      'get_started': 'Shuru Karein',
      'save': 'Save',
      'done': 'Done',
      'retry': 'Dobara Koshish Karein',
      'submit': 'Submit',
      'search': 'Search',
      'loading': 'Load ho raha hai...',

      // Home Screen
      'search_home_hint': 'Sports, grounds, academies search karein...',
      'recommended_for_you': 'AAPKE LIYE RECOMMENDED',
      'ready_next_game': 'Agli game ke liye taiyaar hain?',
      'book_ground': 'Ground Book Karein',
      'explore_academy': 'Academy Dekhein',
      'quick_actions': 'Quick Actions',
      'book_train': 'BOOK AUR TRAIN',
      'compete_shop': 'COMPETE AUR SHOP',
      'community_ai': 'COMMUNITY AUR AI',
      'ground': 'Ground',
      'academy': 'Academy',
      'coach': 'Coach',
      'book_slot': 'Slot Book Karein',
      'join_batch': 'Batch Join Karein',
      'coach_sessions': '1-on-1 Sessions',
      'featured_venues': 'Top Grounds',
      'live_matches': 'Live Matches',
      'view_all': 'Sabhi Dekhein',

      // Matches Screen
      'matches_title': 'Matches',
      'nearby_games': 'Paas ke games',
      'all_india_tournaments': 'All India tournaments',

      // Grounds Screen
      'find_grounds': 'Grounds aur Courts Khojein',
      'search_grounds_hint': 'Ground, court ya sport search karein',
      'my_bookings': 'Meri Bookings',

      // Profile Screen
      'my_profile': 'Sports Profile',
      'edit_profile': 'Profile Edit Karein',
      'my_stats': 'Mere Stats',
      'my_achievements': 'Achievements',

      // Organizer & Partner Dashboards
      'organizer_hub': 'Organizer Hub',
      'ground_academies_hub': 'Ground & Academies',
      'dashboard': 'Dashboard',
      'my_events': 'Mere Events',
      'create_event': 'Event Banayein',
      'teams': 'Teams',
      'team_approvals': 'Team Approvals',
      'players': 'Players',
      'fixtures': 'Fixtures',
      'results': 'Results',
      'rules': 'Rules aur Regulations',
      'wallet': 'Wallet aur Payouts',
      'notifications': 'Notifications',
    },

    // 4. Marathi (मराठी)
    'mr': {
      'app_name': 'PlayXera',
      'home': 'मुख्यपृष्ठ',
      'explore': 'एक्सप्लोर',
      'book': 'बुकिंग',
      'matches': 'सामने',
      'grounds': 'मैदाने',
      'academies': 'अकादमी',
      'coaches': 'प्रशिक्षक',
      'tournaments': 'स्पर्धा',
      'profile': 'प्रोफाइल',
      'settings': 'सेटिंग्ज',
      'settings_title': 'सेटिंग्ज आणि प्राधान्ये',
      'legal_policies_header': 'कायदेशीर आणि धोरणे',
      'preferences_header': 'प्राधान्ये आणि सूचना',
      'language_option': 'भाषा / Language',
      'language_option_sub': 'अॅपची पसंतीची भाषा निवडा',
      'select_language': 'भाषा निवडा',
      'matches_fixtures': 'सामने आणि वेळापत्रक',
      'all_matches': 'सर्व सामने',
      'live': 'थेट (Live)',
      'upcoming': 'आगामी',
      'completed': 'पूर्ण झालेले',
      'nearby': 'जवळपास',
      'all_india': 'संपूर्ण भारत',
      'next': 'पुढे',
      'get_started': 'सुरू करा',
      'save': 'जतन करा',
      'cancel': 'रद्द करा',
      'logout': 'लॉग आउट',
    },

    // 5. Bengali (বাংলা)
    'bn': {
      'app_name': 'PlayXera',
      'home': 'হোম',
      'explore': 'এক্সপ্লোর',
      'book': 'বুকিং',
      'matches': 'ম্যাচ',
      'grounds': 'মাঠ',
      'academies': 'একাডেমি',
      'coaches': 'কোচ',
      'tournaments': 'টুর্নামেন্ট',
      'profile': 'প্রোফাইল',
      'settings': 'সেটিংস',
      'settings_title': 'সেটিংস ও পছন্দসমূহ',
      'legal_policies_header': 'আইনি ও নীতিমালা',
      'preferences_header': 'পছন্দ ও বিজ্ঞপ্তি',
      'language_option': 'ভাষা / Language',
      'language_option_sub': 'আপনার পছন্দের ভাষা নির্বাচন করুন',
      'select_language': 'ভাষা নির্বাচন করুন',
      'matches_fixtures': 'ম্যাচ ও ফিক্সচার',
      'all_matches': 'সব ম্যাচ',
      'live': 'লাইভ',
      'upcoming': 'আসন্ন',
      'completed': 'সমাপ্ত',
      'nearby': 'কাছাকাছি',
      'all_india': 'সমগ্র ভারত',
      'next': 'পরবর্তী',
      'get_started': 'শুরু করুন',
      'save': 'সংরক্ষণ',
      'cancel': 'বাতিল',
      'logout': 'লগ আউট',
    },

    // 6. Gujarati (ગુજરાતી)
    'gu': {
      'app_name': 'PlayXera',
      'home': 'હોમ',
      'explore': 'એક્સપ્લોર',
      'book': 'બુકિંગ',
      'matches': 'મેચ',
      'grounds': 'મેદાનો',
      'academies': 'અકાદમી',
      'coaches': 'કોચ',
      'tournaments': 'ટૂર્નામેન્ટ',
      'profile': 'પ્રોફાઇલ',
      'settings': 'સેટિંગ્સ',
      'settings_title': 'સેટિંગ્સ અને પસંદગીઓ',
      'language_option': 'ભાષા / Language',
      'language_option_sub': 'તમારી પસંદગીની ભાષા પસંદ કરો',
      'select_language': 'ભાષા પસંદ કરો',
      'matches_fixtures': 'મેચ અને સમયપત્રક',
      'all_matches': 'બધી મેચ',
      'live': 'લાઇવ',
      'upcoming': 'આગામી',
      'completed': 'પૂર્ણ',
      'nearby': 'નજીકમાં',
      'all_india': 'સમગ્ર ભારત',
      'next': 'આગળ',
      'get_started': 'શરૂ કરો',
      'save': 'સાચવો',
      'cancel': 'રદ કરો',
      'logout': 'લૉગ આઉટ',
    },

    // 7. Tamil (தமிழ்)
    'ta': {
      'app_name': 'PlayXera',
      'home': 'முகப்பு',
      'explore': 'ஆராயுங்கள்',
      'book': 'முன்பதிவு',
      'matches': 'போட்டிகள்',
      'grounds': 'மைதானங்கள்',
      'academies': 'அகாடமிகள்',
      'coaches': 'பயிற்சியாளர்கள்',
      'tournaments': 'போட்டித் தொடர்கள்',
      'profile': 'சுயவிவரம்',
      'settings': 'அமைப்புகள்',
      'settings_title': 'அமைப்புகள் மற்றும் விருப்பங்கள்',
      'language_option': 'மொழி / Language',
      'language_option_sub': 'விருப்பமான மொழியைத் தேர்ந்தெடுக்கவும்',
      'select_language': 'மொழியைத் தேர்ந்தெடுக்கவும்',
      'matches_fixtures': 'போட்டிகள்',
      'all_matches': 'அனைத்து போட்டிகள்',
      'live': 'நேரலை',
      'upcoming': 'வரவிருக்கும்',
      'completed': 'முடிந்தவை',
      'nearby': 'அருகிலுள்ள',
      'all_india': 'இந்தியா முழுவதும்',
      'next': 'அடுத்து',
      'get_started': 'தொடங்குங்கள்',
      'save': 'சேமி',
      'cancel': 'ரத்துசெய்',
      'logout': 'வெளியேறு',
    },

    // 8. Telugu (తెలుగు)
    'te': {
      'app_name': 'PlayXera',
      'home': 'హోమ్',
      'explore': 'అన్వేషించండి',
      'book': 'బుకింగ్',
      'matches': 'మ్యాచ్‌లు',
      'grounds': 'మైదానాలు',
      'academies': 'అకాడమీలు',
      'coaches': 'కోచ్‌లు',
      'tournaments': 'టోర్నమెంట్‌లు',
      'profile': 'ప్రొఫైల్',
      'settings': 'సెట్టింగ్‌లు',
      'settings_title': 'సెట్టింగ్‌లు & ప్రాధాన్యతలు',
      'language_option': 'భాష / Language',
      'language_option_sub': 'మీకు నచ్చిన భాషను ఎంచుకోండి',
      'select_language': 'భాషను ఎంచుకోండి',
      'matches_fixtures': 'మ్యాచ్‌లు & షెడ్యూల్',
      'all_matches': 'అన్ని మ్యాచ్‌లు',
      'live': 'లైవ్',
      'upcoming': 'రాబోయే',
      'completed': 'పూర్తయినవి',
      'nearby': 'సమీపంలోని',
      'all_india': 'భారతదేశం అంతటా',
      'next': 'తరువాత',
      'get_started': 'ప్రారంభించండి',
      'save': 'సేవ్ చేయండి',
      'cancel': 'రద్దు చేయండి',
      'logout': 'లాగ్ అవుట్',
    },

    // 9. Punjabi (ਪੰਜਾਬੀ)
    'pa': {
      'app_name': 'PlayXera',
      'home': 'ਹੋਮ',
      'explore': 'ਐਕਸਪਲੋਰ',
      'book': 'ਬੁਕਿੰਗ',
      'matches': 'ਮੈਚ',
      'grounds': 'ਮੈਦਾਨ',
      'academies': 'ਅਕੈਡਮੀਆਂ',
      'coaches': 'ਕੋਚ',
      'tournaments': 'ਟੂਰਨਾਮੈਂਟ',
      'profile': 'ਪ੍ਰੋਫਾਈਲ',
      'settings': 'ਸੈਟਿੰਗਾਂ',
      'settings_title': 'ਸੈਟਿੰਗਾਂ ਅਤੇ ਤਰਜੀਹਾਂ',
      'language_option': 'ਭਾਸ਼ਾ / Language',
      'language_option_sub': 'ਆਪਣੀ ਪਸੰਦੀਦਾ ਭਾਸ਼ਾ ਚੁਣੋ',
      'select_language': 'ਭਾਸ਼ਾ ਚੁਣੋ',
      'matches_fixtures': 'ਮੈਚ ਅਤੇ ਸ਼ਡਿਊਲ',
      'all_matches': 'ਸਾਰੇ ਮੈਚ',
      'live': 'ਲਾਈਵ',
      'upcoming': 'ਆਉਣ ਵਾਲੇ',
      'completed': 'ਪੂਰੇ ਹੋਏ',
      'nearby': 'ਨੇੜੇ',
      'all_india': 'ਪੂਰੇ ਭਾਰਤ ਵਿੱਚ',
      'next': 'ਅੱਗੇ',
      'get_started': 'ਸ਼ੁਰੂ ਕਰੋ',
      'save': 'ਸੰਭਾਲੋ',
      'cancel': 'ਰੱਦ ਕਰੋ',
      'logout': 'ਲੌਗ ਆਉਟ',
    },

    // 10. Spanish (Español)
    'es': {
      'app_name': 'PlayXera',
      'home': 'Inicio',
      'explore': 'Explorar',
      'book': 'Reservar',
      'matches': 'Partidos',
      'grounds': 'Canchas',
      'academies': 'Academias',
      'coaches': 'Entrenadores',
      'tournaments': 'Torneos',
      'profile': 'Perfil',
      'settings': 'Configuración',
      'settings_title': 'Ajustes y Preferencias',
      'legal_policies_header': 'LEGAL Y POLÍTICAS',
      'preferences_header': 'PREFERENCIAS Y NOTIFICACIONES',
      'language_option': 'Idioma / Language',
      'language_option_sub': 'Elige tu idioma preferido para la interfaz',
      'select_language': 'Seleccionar Idioma',
      'matches_fixtures': 'Partidos y Calendario',
      'all_matches': 'Todos los Partidos',
      'live': 'En Vivo',
      'upcoming': 'Próximos',
      'completed': 'Completados',
      'nearby': 'Cercanos',
      'all_india': 'Toda la India',
      'next': 'Siguiente',
      'get_started': 'Comenzar',
      'save': 'Guardar',
      'cancel': 'Cancelar',
      'logout': 'Cerrar Sesión',
    },
  };

  String translate(String key) {
    final langKey = locale.languageCode == 'en' && locale.countryCode == 'IN'
        ? 'hinglish'
        : locale.languageCode;

    // Check selected language dictionary, fallback to English, fallback to key itself
    return _localizedValues[langKey]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .any((l) => l.languageCode == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension LocalizationExtension on BuildContext {
  String tr(String key) {
    return AppLocalizations.of(this).translate(key);
  }
}
