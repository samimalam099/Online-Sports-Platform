export interface PolicySeedData {
  type: string;
  title: string;
  description: string;
  summary: string;
  content: string;
  contentHindi?: string;
}

export const PLAYXERA_POLICY_CONFIG = {
  companyName: process.env.PLAYXERA_COMPANY_NAME || 'Playxera Sports Platform',
  platformName: 'Playxera',
  contactEmail: process.env.PLAYXERA_SUPPORT_EMAIL || 'support@playxera.com',
  grievanceEmail: process.env.PLAYXERA_GRIEVANCE_EMAIL || 'grievance@playxera.com',
  registeredAddress: process.env.PLAYXERA_REGISTERED_ADDRESS || 'Registered Office details configurable upon corporate establishment',
  governingLaw: 'Laws of India',
  jurisdiction: 'Courts having competent jurisdiction in India',
  paymentGatewayNotice: 'Payments processed securely via authorized Reserve Bank of India (RBI) compliant payment aggregators.',
};

export const INITIAL_POLICIES: PolicySeedData[] = [
  {
    type: 'TERMS_AND_CONDITIONS',
    title: 'Terms & Conditions',
    description: 'Master platform agreement governing usage of Playxera by Players, Ground Owners, Coaches, and Organizers.',
    summary: 'Rules for account registration, role responsibilities, fair play, bookings, payment obligations, liability limitations, and dispute resolution.',
    content: `# PLAYXERA TERMS & CONDITIONS

**Effective Date:** October 14, 2026
**Version:** 1.0 (Ready for Legal Review)

### 1. ACCEPTANCE OF TERMS
Welcome to Playxera ("Platform", "we", "us", or "our"), an online sports management and facility booking platform operated by ${PLAYXERA_POLICY_CONFIG.companyName}. By downloading, accessing, or using the Playxera mobile application or web portal, you agree to be bound by these Terms & Conditions ("Terms"). If you do not agree, do not use the Platform.

### 2. ELIGIBILITY & USER ROLES
2.1 **Age Requirement:** You must be at least 18 years of age or possess legal parental/guardian consent if you are a minor under the Indian Contract Act, 1872.
2.2 **User Roles:** The Platform provides dedicated functionalities for:
- **Players:** Discover venues, book slots, register for tournaments, track performances, and join coaching.
- **Ground Owners:** List grounds, manage resource slots, set pricing, and verify bookings.
- **Sports Coaches:** Offer 1-on-1 and group coaching sessions, manage schedules, and evaluate player performance.
- **Event Organizers:** Host tournaments, create match fixtures, manage team registrations, and record live scores.
- **Administrators:** Platform oversight, KYC verification, report reviews, and policy compliance.

### 3. ACCURATE INFORMATION & ACCOUNT SECURITY
3.1 You agree to provide true, accurate, current, and complete information during registration.
3.2 You are solely responsible for maintaining the confidentiality of your credentials and OTPs.
3.3 Playxera reserves the right to suspend or terminate accounts that provide misleading information or engage in identity misrepresentation.

### 4. BOOKINGS, PAYMENTS & ESCROW FACILITATION
4.1 Playxera acts as a digital technology intermediary facilitating sports services between independent service providers (Ground Owners, Coaches, Organizers) and users.
4.2 All fees are quoted in Indian Rupees (INR). Applicable taxes (e.g. GST) and convenience fees are itemized before checkout.
4.3 Payment processing is handled via authorized and compliant payment aggregators. Playxera does not store complete card credentials.

### 5. CANCELLATION & REFUNDS
5.1 Cancellations and refunds are governed strictly by the **Playxera Refund & Cancellation Policy**.
5.2 Customer ground cancellations are subject to our tiered timeline rules:
- At least 24 hours prior to slot: 100% eligible refund.
- 12 to 24 hours prior to slot: 50% eligible refund.
- Less than 12 hours prior to slot: 0% standard refund.
5.3 If a Ground Owner or Organizer cancels an event/slot, customers receive a 100% refund.

### 6. PROHIBITED CONDUCT
You agree not to:
- Make fraudulent or fake bookings.
- Engage in unsportsmanlike conduct, verbal abuse, or harassment towards other users, coaches, or venue staff.
- Tamper with live match scoring or tournament fixtures.
- Reverse engineer or exploit the Platform's APIs or infrastructure.

### 7. INTELLECTUAL PROPERTY
All logos, UI components, code, scoring algorithms, and brand assets of Playxera belong exclusively to the operator. User-generated content (team logos, player photos) remains the property of the respective user while granting Playxera a non-exclusive license for platform display.

### 8. LIMITATION OF LIABILITY
8.1 Sports activities carry inherent risks of bodily injury. Users participate at their own risk. Playxera and venue partners are not liable for accidental sports injuries sustained during match play or training sessions.
8.2 To the maximum extent permitted by applicable Indian law, Playxera's aggregate liability for direct damages arising out of platform facilitation is limited to the fees collected by Playxera for the affected booking.

### 9. GOVERNING LAW & DISPUTE RESOLUTION
These Terms are governed by the ${PLAYXERA_POLICY_CONFIG.governingLaw}. Any disputes shall be subject to amicable conciliation for 30 days, failing which the courts of ${PLAYXERA_POLICY_CONFIG.jurisdiction} shall have exclusive jurisdiction.

### 10. GRIEVANCES & CONTACT
For any grievances or questions, contact our Grievance Officer at:
- **Email:** ${PLAYXERA_POLICY_CONFIG.grievanceEmail}
- **Support:** ${PLAYXERA_POLICY_CONFIG.contactEmail}
- **Address:** ${PLAYXERA_POLICY_CONFIG.registeredAddress}
`,
    contentHindi: `# प्लेक्सेरा नियम एवं शर्तें

**प्रभावी तिथि:** 14 अक्टूबर, 2026
**संस्करण:** 1.0 (कानूनी और संचालन हेतु मान्य)

### 1. नियमों की स्वीकृति
प्लेक्सेरा ("प्लेटफ़ॉर्म", "हम", या "हमारा") में आपका स्वागत है। प्लेक्सेरा एक ऑनलाइन स्पोर्ट्स मैनेजमेंट और ग्राउंड बुकिंग प्लेटफ़ॉर्म है जिसका संचालन ${PLAYXERA_POLICY_CONFIG.companyName} द्वारा किया जाता है। प्लेक्सेरा मोबाइल ऐप का उपयोग या एक्सेस करके, आप इन नियमों और शर्तों ("नियम") से बंधे रहने के लिए सहमत होते हैं। यदि आप सहमत नहीं हैं, तो कृपया प्लेटफ़ॉर्म का उपयोग न करें।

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
- **ईमेल:** ${PLAYXERA_POLICY_CONFIG.grievanceEmail}
- **सपोर्ट:** ${PLAYXERA_POLICY_CONFIG.contactEmail}
- **पता:** ${PLAYXERA_POLICY_CONFIG.registeredAddress}
`,
  },
  {
    type: 'PRIVACY_POLICY',
    title: 'Privacy Policy',
    description: 'Data protection, collection, retention, and user privacy rights under applicable data protection laws.',
    summary: 'Explanation of collected data, location usage for nearby venues, storage of profile info, no storage of raw card credentials, and user deletion rights.',
    content: `# PLAYXERA PRIVACY POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0 (Ready for Legal Review)

### 1. OVERVIEW
Playxera ("we", "us") values your privacy. This Privacy Policy details how we collect, store, process, and protect your personal information in compliance with the Information Technology Act, 2000, and the Digital Personal Data Protection (DPDP) Act, 2023.

### 2. INFORMATION WE COLLECT
We only collect data necessary to provide our sports services:
2.1 **Account & Identity:** Name, email address, mobile number, user role (Player, Coach, Organizer, Ground Owner), encrypted password hash.
2.2 **Sports Profiles:** Preferred sports, playing positions, skill levels, match records, performance ratings, and uploaded profile pictures.
2.3 **Transaction & Booking Records:** Ground reservations, tournament registrations, coaching sessions, order IDs, booking dates, payment timestamps, and refund records.
2.4 **Location Data:** When permitted by the user, we access device location strictly to display nearby sports grounds, turf venues, and academies using map navigation. We do NOT track continuous background location when the app is closed.
2.5 **Communications & Notifications:** Push notification tokens (FCM) used solely to send booking confirmations, match reminders, and status updates.

### 3. PAYMENT DATA SECURITY
Playxera does **NOT** store raw debit/credit card numbers, CVVs, or bank net-banking passwords. All payment transactions are handled through certified PCI-DSS compliant payment gateways and RBI-authorized aggregators.

### 4. HOW WE USE YOUR DATA
- To confirm ground and facility slot reservations.
- To organize match fixtures, teams, and tournament standings.
- To facilitate player-coach training relationships.
- To process valid refund transactions and financial reconciliation.
- To maintain audit logs and detect fraudulent bookings.

### 5. DATA SHARING & THIRD PARTIES
- **Venue Owners & Coaches:** Necessary booking identifiers (player name, slot time, contact phone) are shared with the booked venue or coach solely for slot fulfillment.
- **Government & Legal Authorities:** Only when mandated by lawful process or court order.
- We **NEVER** sell or monetize your personal information to third-party advertising brokers.

### 6. DATA RETENTION & USER RIGHTS
6.1 **Access & Correction:** You can view and update your profile details directly from the app.
6.2 **Right to Erasure / Deletion:** Users may request account and personal data deletion via Profile Settings or by emailing ${PLAYXERA_POLICY_CONFIG.grievanceEmail}. We will delete personal records within 30 days, retaining only legally required financial transaction audit records.

### 7. SECURITY SAFEGUARDS
We maintain industry-standard administrative, technical, and physical security measures, including bcrypt password hashing, JWT authentication tokens, and SSL/TLS encrypted data transmission.

### 8. GRIEVANCE OFFICER
In accordance with the Information Technology (Intermediary Guidelines and Digital Media Ethics Code) Rules:
- **Designation:** Grievance Officer, Playxera
- **Email:** ${PLAYXERA_POLICY_CONFIG.grievanceEmail}
- **Response Timeline:** Within 15 working days.
`,
    contentHindi: `# प्लेक्सेरा गोपनीयता नीति (संक्षेप)
- हम केवल वही जानकारी एकत्र करते हैं जो आपकी स्पोर्ट्स प्रोफाइल, बुकिंग और मैच के लिए जरूरी है।
- आपका लोकेशन केवल पास के ग्राउंड ढूंढने के लिए इस्तेमाल होता है।
- हम आपके बैंक कार्ड नंबर या सीवीवी स्टोर नहीं करते हैं।
- आप कभी भी अपना अकाउंट और डेटा डिलीट करने का अनुरोध कर सकते हैं।
`,
  },
  {
    type: 'REFUND_CANCELLATION',
    title: 'Refund & Cancellation Policy',
    description: 'Mandatory rules for ground bookings, event registrations, organizer cancellations, and payment failures.',
    summary: '24-hour full refund, 12-24 hour 50% refund, under 12 hours 0% refund, 100% refund for venue cancellations, integer paise precision.',
    content: `# PLAYXERA REFUND & CANCELLATION POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0 (Mandatory & Operational)

This policy establishes the authoritative rules governing cancellations and refunds across the Playxera platform. All refund calculations are computed on the backend server using integer currency units (paise) to prevent floating-point rounding errors.

---

### SECTION 1: GROUND & FACILITY BOOKING RULES

#### RULE A: 100% REFUND (>= 24 Hours Notice)
If a customer cancels a confirmed ground or turf booking at least **24 hours** before the scheduled slot start time:
- **Refund:** 100% of the eligible booking amount.
- **Retained Amount:** 0%.
- A cancellation request and refund transaction record are generated immediately.
- The booking status transitions to \`CANCELLED\`.
- The user is notified via push notification and email.

#### RULE B: 50% REFUND (12 to 24 Hours Notice)
If a customer cancels between **12 hours and 23 hours 59 minutes** before the scheduled slot start time:
- **Refund:** 50% of the eligible booking amount.
- **Retained Amount:** 50% retained by the venue/platform as compensation for late slot lock.
- The exact refund amount and retained amount are clearly displayed to the user for explicit confirmation before cancellation is executed.
- The backend logs the calculation reason and generates the appropriate transaction.

#### RULE C: 0% STANDARD REFUND (< 12 Hours Notice)
If a customer cancels less than **12 hours** before the scheduled slot start time:
- **Refund:** 0% under the standard customer-cancellation policy.
- **Reason:** The venue reserved the slot exclusively, preventing other players from reserving the playing time.
- **Prominent Disclosure:** This 0% policy is prominently displayed before booking payment and prior to cancellation confirmation.
- **Admin Exceptional Review:** In cases of documented force majeure (severe medical emergency, extreme weather closure), users may request an Admin Review for exceptional discretionary relief.

---

### SECTION 2: ORGANIZER / GROUND OWNER CANCELLATION (RULE D)
If a confirmed booking or sports event is cancelled by the **Ground Owner, Event Organizer, or Platform Administrator** (due to maintenance, double-booking, or weather hazard):
- **Refund:** **100% refund** of all eligible amounts paid by the customer.
- **No Penalties:** The customer's 12-hour penalty does NOT apply.
- Affected users are immediately notified.
- The cancellation initiator ID, role, and mandatory reason are permanently logged.

---

### SECTION 3: PAYMENT FAILURE & RECONCILIATION (RULE E)
If a payment fails or times out, but funds are debited from the customer's account:
- Playxera does **NOT** initiate a second charge automatically.
- The platform reconciles the transaction with the payment provider / bank transaction records.
- If verified as debited without booking fulfillment, a full reversal/refund is initiated within 5–7 banking days.
- A "Pending Reconciliation" status is presented to the user during verification.

---

### SECTION 4: CALCULATION PRINCIPLES & TRANSPARENCY (RULE F)
1. **Source of Truth:** All refund quotes and amounts are calculated strictly on the NestJS backend. Amounts supplied by the client application are never trusted.
2. **Itemized Transparency:**
   - **Original Amount Paid:** Total gross amount received.
   - **Eligible Booking Amount:** The base slot and equipment fees subject to refund.
   - **Refund Percentage:** 100%, 50%, or 0%.
   - **Refund Amount (in ₹ and paise):** Calculated as \`Math.round(EligibleAmount * (Percent / 100))\`.
   - **Retained Amount:** Balance retained.
   - **Taxes & Platform Fees:** Government GST and platform convenience fees are subject to statutory compliance and clearly itemized.

---

### SECTION 5: TOURNAMENTS, MATCHES & COACHING SESSIONS
- **Tournament Entries:** Subject to tournament-specific registration deadlines. Cancellations after fixture generation are non-refundable unless the tournament itself is called off.
- **Coaching Sessions:** 1-on-1 sessions can be rescheduled up to 12 hours prior with mutual coach agreement. Cancellations initiated by the Coach receive a 100% refund.
- **Marketplace Orders:** Returnable within 7 days of delivery for defective or unused goods in original packaging.
`,
    contentHindi: `# रिफंड और कैंसलेशन नीति (महत्वपूर्ण बिंदु)
1. **24 घंटे से पहले कैंसल करने पर:** 100% पूरा रिफंड मिलेगा।
2. **12 से 24 घंटे के बीच कैंसल करने पर:** 50% रिफंड मिलेगा और 50% चार्ज कटेगा।
3. **12 घंटे से कम समय में:** 0% रिफंड (कोई रिफंड नहीं मिलेगा)। यह नियम बुकिंग के समय स्पष्ट रूप से दिखाया जाता है।
4. **अगर ग्राउंड मालिक या आयोजक कैंसल करे:** 100% पूरा रिफंड तुरंत यूजर को दिया जाएगा।
5. **पैसा कट गया पर बुकिंग नहीं हुई:** 5 से 7 दिनों में बैंक खाते में स्वतः वापस आ जाएगा।
`,
  },
  {
    type: 'BOOKING_POLICY',
    title: 'Booking Policy',
    description: 'Guidelines on reservation holds, check-in requirements, slot usage, and facility rules.',
    summary: '10-minute hold reservation timers, QR code check-in, footwear requirements, and punctuality rules.',
    content: `# PLAYXERA BOOKING POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0

### 1. RESERVATION & SLOT HOLD
1.1 When you select a time slot, Playxera holds the reservation temporarily for **10 minutes** to allow payment completion.
1.2 If payment is not completed within 10 minutes, the hold expires automatically, and the slot is released to other users.

### 2. VENUE CHECK-IN & QR VERIFICATION
2.1 Customers must arrive at the venue at least **10 minutes** prior to slot start time.
2.2 Present the digital Booking Pass with QR Code from the app at the venue reception for check-in verification.
2.3 Only the user whose account booked the slot (or team captain) is authorized to check in.

### 3. APPROPRIATE ATTIRE & CODE OF CONDUCT
3.1 Proper sports footwear is strictly required (turf shoes / non-marking shoes as specified per venue). Metal spikes are strictly prohibited on synthetic turfs.
3.2 Users must adhere to ground limits and vacate the pitch promptly when the slot concludes.
`,
  },
  {
    type: 'GROUND_ACADEMY_POLICY',
    title: 'Ground & Academy Policy',
    description: 'Standards for turf facilities, sports academies, owner responsibilities, and listings integrity.',
    summary: 'Verification obligations, accurate pricing, floodlights/amenity availability, safety standards, and dispute protocols.',
    content: `# PLAYXERA GROUND & ACADEMY POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0

### 1. LISTING ACCURACY & VERIFICATION
1.1 Ground Owners and Academy Directors must submit valid documentation for Admin verification prior to public directory listing.
1.2 All details including pitch dimensions, turf type, floodlight availability, drinking water, and parking must be accurate.

### 2. OWNER CANCELLATION RESTRICTIONS
2.1 Ground Owners may not cancel confirmed customer bookings except under unavoidable safety emergencies (flooding, electrical damage).
2.2 Any owner-initiated cancellation mandates an immediate **100% refund** to the customer. Repeated cancellations by an owner may lead to listing suspension.

### 3. DAMAGES & SAFETY
3.1 Users are liable for intentional damage caused to venue facilities or rented equipment.
3.2 Venues must maintain first-aid kits on premises.
`,
  },
  {
    type: 'ORGANIZER_EVENT_POLICY',
    title: 'Organizer and Event Policy',
    description: 'Regulations for hosting tournaments, creating fixtures, entry fee collection, and fair competition.',
    summary: 'Fair play rules, fixture generation deadlines, umpire decisions, weather policies, and prize distribution.',
    content: `# PLAYXERA ORGANIZER & EVENT POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0

### 1. TOURNAMENT CREATION & ENTRY FEES
1.1 Organizers must clearly state all tournament details: format (League, Knockout, Group+Knockout), ball type, overs/duration, registration deadline, and entry fees.
1.2 Entry fees are collected securely through Playxera. Organizers must not demand unlisted offline cash fees.

### 2. FIXTURES & RESCHEDULING
2.1 Fixtures once published cannot be arbitrarily altered without notifying team captains.
2.2 In case of inclement weather, organizers must make reasonable efforts to reschedule matches before declaring a washout or cancellation.
`,
  },
  {
    type: 'SPORTS_COACH_POLICY',
    title: 'Sports Coach Policy',
    description: 'Standards for certified coaches, session scheduling, player safety, and minor athlete protection.',
    summary: 'Coach verification badges, online/offline session etiquette, minor safety, and zero harassment tolerance.',
    content: `# PLAYXERA SPORTS COACH POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0

### 1. COACH QUALIFICATIONS & BADGES
1.1 Coach profiles display "Verified" only after administrative verification of coaching credentials, certificates, or competitive experience.
1.2 Unverified coaches may offer sessions but must not advertise false accreditations.

### 2. MINOR SAFETY & CONDUCT
2.1 Training sessions involving players under 18 years of age require parental/guardian awareness and consent.
2.2 In offline sessions, training must occur in open, visible sports facilities.
2.3 Zero tolerance policy: Any physical, verbal, or sexual harassment will result in immediate permanent banning and reporting to law enforcement.
`,
  },
  {
    type: 'PAYMENT_WALLET_POLICY',
    title: 'Payment and Wallet Policy',
    description: 'Terms regarding in-app wallet, deposits, promotional credits, transaction history, and fee breakdown.',
    summary: 'INR currency, wallet usage, 2% platform convenience fee, 18% GST tax disclosure, and reversal processing.',
    content: `# PLAYXERA PAYMENT & WALLET POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0

### 1. CURRENCY & CHARGES
1.1 All transactions and balances on Playxera are denominated in Indian Rupees (₹ / INR).
1.2 Each checkout displays an explicit fee breakdown:
- Base Service / Slot Fee
- Equipment Rental (if selected)
- Platform Convenience Fee (2%)
- Goods & Services Tax (GST 18%)
- Total Payable

### 2. PLAYXERA WALLET
2.1 The Playxera Wallet enables instant checkouts and expedited refund credits.
2.2 Wallet deposits can be added via authorized payment gateways. Promotional welcome bonus credits cannot be withdrawn to external bank accounts.
`,
  },
  {
    type: 'COMMUNITY_GUIDELINES',
    title: 'Community Guidelines',
    description: 'Code of conduct promoting sportsmanship, respect, fair play, and zero tolerance for abuse.',
    summary: 'Fair play, no match fixing, respectful chat, honest scorecards, and account sanctions for violations.',
    content: `# PLAYXERA COMMUNITY GUIDELINES

**Effective Date:** October 14, 2026
**Version:** 1.0

### 1. SPIRIT OF THE GAME
1.1 Playxera is dedicated to elevating grassroots sports. Treat fellow players, umpires, coaches, and facility staff with respect and dignity.
1.2 Violence, hate speech, vulgarity, or discrimination based on caste, religion, gender, or ethnicity will not be tolerated.

### 2. INTEGRITY OF SCORING
2.1 Live match scoring and player statistics must reflect truthful play. Falsifying scorecards or stats is grounds for tournament disqualification.
`,
  },
  {
    type: 'MARKETPLACE_POLICY',
    title: 'Marketplace Policy',
    description: 'E-commerce rules for sports equipment, inventory authenticity, returns, and seller guidelines.',
    summary: '7-day return policy for unused gear, authentic brand guarantees, seller shipping obligations, and warranty claims.',
    content: `# PLAYXERA MARKETPLACE POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0

### 1. PRODUCT AUTHENTICITY
1.1 Sellers and brand partners on Playxera must supply 100% genuine, authentic sports gear and equipment.
1.2 Counterfeit or replica items falsely branded as original are strictly prohibited.

### 2. 7-DAY RETURN POLICY
2.1 Customers may initiate a return request within **7 days** of delivery for defective items or size mismatch.
2.2 Items must be unused, in original packaging with intact product tags.
`,
  },
  {
    type: 'PLAYER_ACCOUNT_POLICY',
    title: 'Player and Account Policy',
    description: 'Guidelines on player identity, unique player codes, skill ratings, and multi-role access.',
    summary: 'Single player code identity, performance stats tracking, role switching security, and account deletion.',
    content: `# PLAYXERA PLAYER & ACCOUNT POLICY

**Effective Date:** October 14, 2026
**Version:** 1.0

### 1. PLAYER IDENTITY & PLAYER CODE
1.1 Each registered player is assigned a unique Player Code (e.g., PX-10293) for team recruitment and official tournament rosters.
1.2 A user may not create multiple duplicate accounts to manipulate tournament rosters or player statistics.

### 2. ROLE CONTEXT SWITCHING
2.1 Users who hold multiple platform roles (e.g. Player who is also a Ground Owner or Coach) may toggle role context using the secure role switcher.
2.2 Access to administrative or partner dashboards requires active verified credentials.
`,
  },
];
