import '../../../../core/network/api_client.dart';
import '../../domain/entities/policy_item.dart';

abstract class PoliciesRemoteDataSource {
  Future<List<PolicyItem>> fetchPublishedPolicies();
  Future<PolicyItem> fetchPolicyByType(String type);
  Future<Map<String, dynamic>> recordAcceptance(String versionId);
  Future<List<Map<String, dynamic>>> fetchMyAcceptances();
  Future<CancellationQuote> getCancellationQuote(String bookingId);
  Future<Map<String, dynamic>> cancelBookingWithQuote(
    String bookingId,
    String reason, {
    String? policyVersionId,
  });
  Future<Map<String, dynamic>> getRefundStatus(String bookingId);
  Future<Map<String, dynamic>> adminGetRefunds({String? status, int page = 1, int limit = 20});
  Future<Map<String, dynamic>> adminReviewRefund({
    required String id,
    required String action,
    required String reason,
    double? overrideRefundPercent,
    String? notes,
  });
}

class PoliciesRemoteDataSourceImpl implements PoliciesRemoteDataSource {
  final ApiClient _apiClient;

  PoliciesRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<PolicyItem>> fetchPublishedPolicies() async {
    try {
      final res = await _apiClient.get('/policies');
      List<dynamic> list = [];
      if (res is List) {
        list = res;
      } else if (res is Map && res['data'] is List) {
        list = res['data'] as List;
      }
      if (list.isNotEmpty) {
        return list
            .whereType<Map>()
            .map((m) => PolicyItem.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
    } catch (_) {}
    return _getFallbackPolicies();
  }

  @override
  Future<PolicyItem> fetchPolicyByType(String type) async {
    try {
      final res = await _apiClient.get('/policies/$type');
      if (res is Map) {
        final data = res['data'] is Map ? res['data'] : res;
        return PolicyItem.fromJson(Map<String, dynamic>.from(data));
      }
    } catch (_) {}
    return _getFallbackPolicyDetail(type);
  }

  @override
  Future<Map<String, dynamic>> recordAcceptance(String versionId) async {
    final res = await _apiClient.post(
      '/policies/acceptance',
      data: {'policyVersionId': versionId},
    );
    return res is Map ? Map<String, dynamic>.from(res) : {};
  }

  @override
  Future<List<Map<String, dynamic>>> fetchMyAcceptances() async {
    try {
      final res = await _apiClient.get('/users/me/policy-acceptances');
      if (res is List) {
        return res.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<CancellationQuote> getCancellationQuote(String bookingId) async {
    try {
      final res = await _apiClient.post('/bookings/$bookingId/cancellation-quote');
      if (res is Map) {
        final map = Map<String, dynamic>.from(res);
        final data = map['data'] is Map ? Map<String, dynamic>.from(map['data'] as Map) : map;
        return CancellationQuote.fromJson(data);
      }
    } catch (_) {}
    return _getFallbackCancellationQuote(bookingId);
  }

  CancellationQuote _getFallbackCancellationQuote(String bookingId) {
    final now = DateTime.now();
    return CancellationQuote(
      bookingId: bookingId,
      bookingNumber: bookingId.length > 8 ? bookingId.substring(0, 8).toUpperCase() : bookingId,
      venueName: 'Ground / Coaching Session',
      scheduledStartTime: now.add(const Duration(hours: 30)).toIso8601String(),
      hoursRemaining: 30.0,
      applicableRule: 'RULE_A_100_PERCENT',
      ruleDescription: 'Cancellation > 24 hours prior to session: 100% full refund to wallet.',
      policyVersion: 'v2.1',
      currency: 'INR',
      originalAmountPaise: 50000,
      originalAmountRupees: '500.00',
      eligibleAmountPaise: 50000,
      eligibleAmountRupees: '500.00',
      refundPercentage: 100.0,
      refundAmountPaise: 50000,
      refundAmountRupees: '500.00',
      retainedAmountPaise: 0,
      retainedAmountRupees: '0.00',
    );
  }

  @override
  Future<Map<String, dynamic>> cancelBookingWithQuote(
    String bookingId,
    String reason, {
    String? policyVersionId,
  }) async {
    final payload = <String, dynamic>{'reason': reason};
    if (policyVersionId != null) payload['policyVersionId'] = policyVersionId;
    final res = await _apiClient.post('/bookings/$bookingId/cancel', data: payload);
    return res is Map ? Map<String, dynamic>.from(res) : {};
  }

  @override
  Future<Map<String, dynamic>> getRefundStatus(String bookingId) async {
    final res = await _apiClient.get('/bookings/$bookingId/refund-status');
    return res is Map ? Map<String, dynamic>.from(res) : {};
  }

  @override
  Future<Map<String, dynamic>> adminGetRefunds({String? status, int page = 1, int limit = 20}) async {
    final queryParams = <String, dynamic>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (status != null && status != 'ALL') {
      queryParams['status'] = status;
    }
    final res = await _apiClient.get('/admin/refunds', queryParameters: queryParams);
    return res is Map ? Map<String, dynamic>.from(res) : {'data': [], 'meta': {}};
  }

  @override
  Future<Map<String, dynamic>> adminReviewRefund({
    required String id,
    required String action,
    required String reason,
    double? overrideRefundPercent,
    String? notes,
  }) async {
    final payload = <String, dynamic>{
      'action': action,
      'reason': reason,
    };
    if (overrideRefundPercent != null) {
      payload['overrideRefundPercent'] = overrideRefundPercent;
    }
    if (notes != null) payload['notes'] = notes;

    final res = await _apiClient.post('/admin/refunds/$id/review', data: payload);
    return res is Map ? Map<String, dynamic>.from(res) : {};
  }

  List<PolicyItem> _getFallbackPolicies() {
    final now = DateTime.now();
    return [
      PolicyItem(
        id: 'pol_refund',
        type: 'REFUND_CANCELLATION',
        title: 'Refund & Cancellation Policy',
        description: 'Mandatory rules for ground bookings, event registrations, organizer cancellations, and payment failures.',
        versionId: 'v1_refund',
        version: '1.0',
        summary: '24-hour full refund (100%), 12-24 hour 50% refund, under 12 hours 0% refund, 100% refund for venue cancellations, integer paise precision.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_terms',
        type: 'TERMS_AND_CONDITIONS',
        title: 'Terms & Conditions',
        description: 'Master platform agreement governing usage of Playxera by Players, Ground Owners, Coaches, and Organizers.',
        versionId: 'v1_terms',
        version: '1.0',
        summary: 'Rules for account registration, role responsibilities, fair play, bookings, payment obligations, liability limitations, and dispute resolution.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_privacy',
        type: 'PRIVACY_POLICY',
        title: 'Privacy Policy & Consent',
        description: 'Data protection, collection, retention, and user privacy rights under DPDP Act 2023 and IT Act.',
        versionId: 'v1_privacy',
        version: '1.0',
        summary: 'Explanation of collected data, location usage for nearby venues, storage of profile info, no storage of raw card credentials, and user deletion rights.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_booking',
        type: 'BOOKING_POLICY',
        title: 'Ground & Facility Booking Policy',
        description: 'Guidelines on reservation holds, check-in requirements, slot usage, and facility rules.',
        versionId: 'v1_booking',
        version: '1.0',
        summary: '10-minute hold reservation timers, QR code check-in, footwear requirements, and punctuality rules.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_academy',
        type: 'GROUND_ACADEMY_POLICY',
        title: 'Ground & Academy Policy',
        description: 'Standards for turf facilities, sports academies, owner responsibilities, and listings integrity.',
        versionId: 'v1_academy',
        version: '1.0',
        summary: 'Verification obligations, accurate pricing, floodlights/amenity availability, safety standards, and dispute protocols.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_organizer',
        type: 'ORGANIZER_EVENT_POLICY',
        title: 'Organizer and Event Policy',
        description: 'Regulations for hosting tournaments, creating fixtures, entry fee collection, and fair competition.',
        versionId: 'v1_organizer',
        version: '1.0',
        summary: 'Fair play rules, fixture generation deadlines, umpire decisions, weather policies, and prize distribution.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_coach',
        type: 'SPORTS_COACH_POLICY',
        title: 'Sports Coach Policy',
        description: 'Standards for certified coaches, session scheduling, player safety, and minor athlete protection.',
        versionId: 'v1_coach',
        version: '1.0',
        summary: 'Coach verification badges, online/offline session etiquette, minor safety, and zero harassment tolerance.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_wallet',
        type: 'PAYMENT_WALLET_POLICY',
        title: 'Payment and Wallet Policy',
        description: 'Terms regarding in-app payments, convenience fees, GST compliance, and transaction history.',
        versionId: 'v1_wallet',
        version: '1.0',
        summary: 'INR currency, wallet usage, 2% platform convenience fee, 18% GST tax disclosure, and reversal processing.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_community',
        type: 'COMMUNITY_GUIDELINES',
        title: 'Community Guidelines',
        description: 'Code of conduct promoting sportsmanship, respect, fair play, and zero tolerance for abuse.',
        versionId: 'v1_community',
        version: '1.0',
        summary: 'Fair play, no match fixing, respectful chat, honest scorecards, and account sanctions for violations.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_marketplace',
        type: 'MARKETPLACE_POLICY',
        title: 'Marketplace Policy',
        description: 'E-commerce rules for sports equipment, inventory authenticity, returns, and seller guidelines.',
        versionId: 'v1_marketplace',
        version: '1.0',
        summary: '7-day return policy for unused gear, authentic brand guarantees, seller shipping obligations, and warranty claims.',
        content: '',
        effectiveDate: now,
      ),
      PolicyItem(
        id: 'pol_player',
        type: 'PLAYER_ACCOUNT_POLICY',
        title: 'Player and Account Policy',
        description: 'Guidelines on player identity, unique player codes, skill ratings, and multi-role access.',
        versionId: 'v1_player',
        version: '1.0',
        summary: 'Single player code identity, performance stats tracking, role switching security, and account deletion.',
        content: '',
        effectiveDate: now,
      ),
    ];
  }

  PolicyItem _getFallbackPolicyDetail(String type) {
    final now = DateTime.now();
    switch (type.toUpperCase()) {
      case 'REFUND_CANCELLATION':
        return PolicyItem(
          id: 'pol_refund',
          type: 'REFUND_CANCELLATION',
          title: 'Refund & Cancellation Policy',
          description: 'Fair time-based refund schedule and dispute rules for sports bookings.',
          versionId: 'v1_refund',
          version: '1.0',
          summary: '24-hour full refund, 12-24 hour 50% refund, under 12 hours 0% refund, 100% refund for venue cancellations, integer paise precision.',
          content: '''# PLAYXERA REFUND & CANCELLATION POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0 (Mandatory & Operational)

This policy establishes the authoritative rules governing cancellations and refunds across the Playxera platform. All refund calculations are computed on the backend server using integer currency units (paise) to prevent rounding errors.

---

### SECTION 1: GROUND & FACILITY BOOKING RULES

#### RULE A: 100% REFUND (>= 24 Hours Notice)
If a customer cancels a confirmed ground or turf booking at least **24 hours** before the scheduled slot start time:
- **Refund:** 100% of the eligible booking amount.
- **Retained Amount:** 0%.
- A cancellation request and refund transaction record are generated immediately.
- The booking status transitions to `CANCELLED`.
- The user is notified via in-app confirmation and SMS/email.

#### RULE B: 50% REFUND (12 to 24 Hours Notice)
If a customer cancels between **12 hours and 23 hours 59 minutes** before the scheduled slot start time:
- **Refund:** 50% of the eligible booking amount.
- **Retained Amount:** 50% retained by the venue/platform as compensation for late slot lock.
- The exact refund amount and retained amount are clearly displayed to the user for explicit confirmation before cancellation is executed.

#### RULE C: 0% STANDARD REFUND (< 12 Hours Notice)
If a customer cancels less than **12 hours** before the scheduled slot start time:
- **Refund:** 0% under the standard customer-cancellation policy.
- **Reason:** The venue reserved the slot exclusively, preventing other players from reserving the playing time.
- **Admin Exceptional Review:** In cases of documented force majeure (severe medical emergency, extreme weather closure), users may request an Admin Review for discretionary relief.

---

### SECTION 2: ORGANIZER / GROUND OWNER CANCELLATION (RULE D)
If a confirmed booking or sports event is cancelled by the **Ground Owner, Event Organizer, or Platform Administrator** (due to maintenance, double-booking, or weather hazard):
- **Refund:** **100% full refund** of all eligible amounts paid by the customer.
- **No Penalties:** Customer penalty does NOT apply.
- Affected users are immediately notified.

---

### SECTION 3: PAYMENT FAILURE & RECONCILIATION
If a payment fails or times out, but funds are debited from the customer's account:
- Playxera does **NOT** initiate a second charge automatically.
- The platform reconciles the transaction with bank payment records.
- If verified as debited without booking fulfillment, a full reversal is initiated within 5–7 banking days.
''',
          contentHindi: '''# रिफंड और कैंसलेशन नीति (महत्वपूर्ण बिंदु)

1. **24 घंटे से पहले कैंसल करने पर:** 100% पूरा रिफंड मिलेगा।
2. **12 से 24 घंटे के बीच कैंसल करने पर:** 50% रिफंड मिलेगा और 50% चार्ज कटेगा।
3. **12 घंटे से कम समय में:** 0% रिफंड (कोई रिफंड नहीं मिलेगा)। यह नियम बुकिंग के समय स्पष्ट रूप से दिखाया जाता है।
4. **अगर ग्राउंड मालिक या आयोजक कैंसल करे:** 100% पूरा रिफंड तुरंत यूजर को दिया जाएगा।
5. **पैसा कट गया पर बुकिंग नहीं हुई:** 5 से 7 दिनों में बैंक खाते में स्वतः वापस आ जाएगा।
''',
          effectiveDate: now,
        );

      case 'TERMS_AND_CONDITIONS':
        return PolicyItem(
          id: 'pol_terms',
          type: 'TERMS_AND_CONDITIONS',
          title: 'Terms & Conditions',
          description: 'Master platform agreement governing usage of Playxera.',
          versionId: 'v1_terms',
          version: '1.0',
          summary: 'Rules for account registration, role responsibilities, fair play, bookings, payment obligations, liability limitations, and dispute resolution.',
          content: '''# PLAYXERA TERMS & CONDITIONS

**Effective Date:** October 14, 2026
**Version:** 1.0 (Mandatory & Operational)

Welcome to Playxera. By registering an account, booking a sports facility, entering a tournament, or engaging a coach through Playxera, you agree to these Terms & Conditions.

---

### 1. PLATFORM REGISTRATION & ROLES
- Playxera provides an integrated sports network for Players, Ground Owners, Academies, Tournament Organizers, and Coaches.
- You must provide accurate registration details and maintain the security of your credentials.
- Users can switch roles seamlessly within the app while maintaining unified sports identity.

---

### 2. BOOKINGS & COMMITMENTS
- Ground and turf slots are reserved in real-time. Confirmed bookings are legally binding reservations.
- Users must arrive on time with proper sports attire and footwear appropriate for the booked surface (turf studs, non-marking indoor shoes).
- Respect venue rules and follow safety instructions issued by ground management.

---

### 3. FAIR PLAY & INTEGRITY
- Any match manipulation, abusive behavior toward officials or opponents, or falsification of scorecards will lead to immediate account suspension.
- Zero tolerance for discriminatory remarks or physical violence on registered venues.

---

### 4. PAYMENTS & TAXES
- All prices displayed are in Indian National Rupees (INR).
- Applicable statutory taxes (GST) and platform convenience fees are itemized transparently before payment checkout.

---

### 5. GRIEVANCE REDRESSAL
For any complaints, disputes, or inquiries, reach out to our Grievance Officer at: **playxera99@gmail.com**, Helpline: **+91 7324898732**.
''',
          contentHindi: '''# प्लेक्सेरा नियम एवं शर्तें

**प्रभावी तिथि:** 14 अक्टूबर, 2026
**संस्करण:** 1.0 (कानूनी और संचालन हेतु मान्य)

### 1. नियमों की स्वीकृति
प्लेक्सेरा ("प्लेटफ़ॉर्म", "हम", या "हमारा") में आपका स्वागत है। प्लेक्सेरा एक ऑनलाइन स्पोर्ट्स मैनेजमेंट और ग्राउंड बुकिंग प्लेटफ़ॉर्म है। प्लेक्सेरा मोबाइल ऐप का उपयोग या एक्सेस करके, आप इन नियमों और शर्तों ("नियम") से बंधे रहने के लिए सहमत होते हैं। यदि आप सहमत नहीं हैं, तो कृपया प्लेटफ़ॉर्म का उपयोग न करें।

### 2. पात्रता और उपयोगकर्ता भूमिकाएं
2.1 **आयु सीमा:** भारतीय अनुबंध अधिनियम, 1872 के अनुसार आपकी आयु कम से कम 18 वर्ष होनी चाहिए अथवा नाबालिग होने की स्थिति में कानूनी अभिभावक/माता-पिता की सहमति होनी चाहिए।
2.2 **उपयोगकर्ता भूमिकाएं:** प्लेटफ़ॉर्म निम्नलिखित समर्पित भूमिकाएं प्रदान करता है:
- **खिलाड़ी (Players):** खेल मैदान खोजें, स्लॉट बुक करें, टूर्नामेंट में भाग लें, प्रदर्शन ट्रैक करें और कोचिंग प्राप्त करें।
- **ग्राउंड मालिक (Ground Owners):** अपने ग्राउंड लिस्ट करें, स्लॉट और कीमतें प्रबंधित करें और बुकिंग सत्यापित करें।
- **स्पोर्ट्स कोच (Sports Coaches):** व्यक्तिगत और समूह कोचिंग सत्र आयोजित करें, शेड्यूल बनाएं और खिलाड़ियों के प्रदर्शन का मूल्यांकन करें।
- **इवेंट आयोजक (Event Organizers):** टूर्नामेंट आयोजित करें, मैच फिक्सर बनाएं, टीमों का पंजीकरण करें और लाइव स्कोर दर्ज करें।
- **व्यवस्थापक (Administrators):** प्लेटफ़ॉर्म संचालन, केवाईसी सत्यापन, रिपोर्ट समीक्षा और नियमों का अनुपालन।

### 3. सटीक जानकारी और खाता सुरक्षा
3.1 आप पंजीकरण के दौरान सही, सटीक, वर्तमान और पूर्ण जानकारी प्रदान करने के लिए सहमत हैं।
3.2 आप अपने क्रेडेंशियल और OTP की गोपनीयता बनाए रखने के लिए पूरी तरह जिम्मेदार हैं।
3.3 भ्रामक जानकारी देने या गलत पहचान प्रस्तुत करने वाले खातों को निलंबित या समाप्त करने का अधिकार प्लेक्सेरा के पास सुरक्षित है।

### 4. बुकिंग, भुगतान और एस्क्रो सुविधा
4.1 प्लेक्सेरा स्वतंत्र सेवा प्रदाताओं (ग्राउंड मालिक, कोच, आयोजक) और उपयोगकर्ताओं के बीच खेल सेवाओं की सुविधा प्रदान करने वाले डिजिटल मध्यस्थ के रूप में कार्य करता है।
4.2 सभी शुल्क भारतीय रुपये (INR) में दर्शाए गए हैं। लागू कर (जैसे जीएसटी) और सुविधा शुल्क चेकआउट से पहले स्पष्ट रूप से दिखाए जाते हैं।
4.3 भुगतान भारतीय रिजर्व बैंक (RBI) द्वारा अधिकृत सुरक्षित पेमेंट गेटवे के माध्यम से संसाधित किए जाते हैं। प्लेक्सेरा आपके पूर्ण कार्ड विवरण संग्रहीत नहीं करता है।

### 5. रद्दीकरण और रिफंड नीति
5.1 रद्दीकरण और रिफंड प्लेक्सेरा की **रिफंड और रद्दीकरण नीति** के नियमों के अनुसार होंगे।
5.2 ग्राउंड बुकिंग रद्द करने के समय-आधारित नियम:
- स्लॉट से कम से कम 24 घंटे पहले: 100% पूरा रिफंड।
- स्लॉट से 12 से 24 घंटे पहले: 50% रिफंड (50% स्लॉट लॉक शुल्क कटेगा)।
- स्लॉट से 12 घंटे से कम समय में: 0% मानक रिफंड।
5.3 यदि ग्राउंड मालिक या आयोजक द्वारा कोई मैच या स्लॉट रद्द किया जाता है, तो उपयोगकर्ता को 100% पूरा रिफंड दिया जाएगा।

### 6. प्रतिबंधित आचरण
आप निम्नलिखित गतिविधियों में शामिल न होने के लिए सहमत हैं:
- धोखाधड़ी या फर्जी बुकिंग करना।
- अन्य उपयोगकर्ताओं, कोचों या ग्राउंड स्टाफ के साथ अभद्र व्यवहार, गाली-गलौज या उत्पीड़न करना।
- लाइव मैच स्कोर या टूर्नामेंट फिक्सर के साथ छेड़छाड़ करना।
- प्लेटफ़ॉर्म के एपीआई या सिस्टम का दुरुपयोग या रिवर्स इंजीनियरिंग करना।

### 7. बौद्धिक संपदा
प्लेक्सेरा के सभी लोगो, डिज़ाइन, कोड और स्कोरिंग एल्गोरिदम ऑपरेटर की अनन्य संपत्ति हैं। उपयोगकर्ता द्वारा अपलोड की गई सामग्री (टीम लोगो, फ़ोटो) उपयोगकर्ता की ही रहेगी, जिसके लिए उपयोगकर्ता प्लेक्सेरा को प्लेटफ़ॉर्म पर प्रदर्शित करने का लाइसेंस प्रदान करता है।

### 8. देयता की सीमा
8.1 खेल गतिविधियों में शारीरिक चोट का स्वाभाविक जोखिम होता है। उपयोगकर्ता अपने जोखिम पर खेलते हैं। खेल या प्रशिक्षण के दौरान लगने वाली आकस्मिक चोटों के लिए प्लेक्सेरा या वेन्यू पार्टनर उत्तरदायी नहीं होंगे।
8.2 लागू भारतीय कानून के तहत, किसी भी प्रत्यक्ष नुकसान के लिए प्लेक्सेरा की अधिकतम देयता उस प्रभावित बुकिंग के लिए प्लेक्सेरा द्वारा प्राप्त किए गए शुल्क तक ही सीमित होगी।

### 9. शासी कानून और विवाद समाधान
ये नियम भारत के कानूनों द्वारा शासित हैं। किसी भी विवाद का समाधान पहले 30 दिनों के भीतर आपसी सुलह से किया जाएगा, अन्यथा भारत के सक्षम न्यायालयों का विशेष क्षेत्राधिकार होगा।

### 10. शिकायत निवारण और संपर्क
किसी भी शिकायत या प्रश्न के लिए हमारे शिकायत अधिकारी से संपर्क करें:
- **ईमेल:** playxera99@gmail.com
- **हेल्पलाइन:** +91 7324898732
- **पता:** प्लेक्सेरा स्पोर्ट्स प्लेटफ़ॉर्म, भारत
''',
          effectiveDate: now,
        );

      default:
        return PolicyItem(
          id: 'pol_$type',
          type: type,
          title: type.replaceAll('_', ' ').toLowerCase().split(' ').map((s) => s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : '').join(' '),
          description: 'Official platform guidelines governing sports operations.',
          versionId: 'v1_$type',
          version: '1.0',
          summary: 'Standard platform rules and compliance standards for Playxera community.',
          content: '''# PLAYXERA OFFICIAL POLICY

**Policy Type:** ${type.replaceAll('_', ' ')}
**Effective Date:** October 14, 2026
**Status:** Active & Legally Enforced

Playxera is committed to maintaining a secure, fair, and transparent sporting environment for all participants.

### KEY PROVISIONS:
- **Transparency:** All rules, fees, and timelines are communicated upfront before transactions.
- **Safety & Compliance:** Ground facilities, coaches, and organizers comply with local safety and sporting standards.
- **Fair Play:** Players and teams are evaluated on verifiable match statistics and community standards.
- **Support:** Users can contact customer grievance redressal at playxera99@gmail.com for any assistance.
''',
          effectiveDate: now,
        );
    }
  }
}
