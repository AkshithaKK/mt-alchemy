# MT Alchemy Corporate Platform

A Flutter + Firebase web platform for MT Alchemy, a people development consultancy run by Kaedae Event Management. It brings four things together in one app: a brand website, a small learning management system (LMS), an online store, and separate portals for learners, employers, trainers and administrators.

Live site: https://mt-alchemy-client.web.app

## Features by module

| Module | What works |
|---|---|
| Website | Home with "I'm browsing as Individual / Employer", About (vision, mission, approach, founder, team), Services for Corporates (shown to employers), Organizations, Corporate Programmes with brochure PDFs, Individual Coaching with FAQs, Impact Stories (search + 9 filters), Insights (articles, guides, resources), Contact. Grouped menus on desktop, a drawer on phones |
| Authentication | Register as Individual, Employer (creates the organisation) or Trainer; login; profile edit; password reset email; role read from Firestore |
| LMS | Learning Hub with all eight brief categories, course cards with instructor, duration, modules, level, rating and price; course detail; free, paid or employer-assigned enrolment; modular course player (text / video / PDF); progress %; assessments with multiple choice, true/false, multiple answer and short answer questions; retake; certificate with QR code and PDF download |
| EQ self-assessment | 20 statements across five areas, a scored profile with strengths, growth areas, tips and suggested courses; saved to the account when signed in |
| Store | Digital and physical products with photos, product detail, cart with discount and shipping rules, checkout, test-mode payment (Successful / Failed / Pending), order confirmation, My Orders tracking, My Digital Products (downloads only after a paid order) |
| Employer | Organisation overview with eight key figures, add employees with department and job role, email invitations, remove with confirmation, purchase seats and assign a course with a deadline, progress table, department performance chart, certificates list, PDF and Excel/CSV export |
| Trainer | Assigned courses, edit learning materials and assessments, learner progress and scores |
| Admin | Overview, courses, products, orders, users, enquiries, organisations, and a Content tab for impact stories, Insights articles, programmes and testimonials; demo-data seeding and an enrolment backfill tool |

## User journeys

- **A. Individual learning:** Register → Learning Hub → course → pay → enrol → player → assessment → pass → certificate
- **B. Digital product:** Store → product → cart → checkout → payment → confirmation → My Digital Products → download
- **C. Physical product:** Store → cart → checkout with shipping address → payment → admin moves the order through Paid → Processing → Shipped → Delivered
- **D. Employer:** Register organisation → add and invite employees → purchase and assign a course → employee sees the assignment and completes it → employer views progress by person and department → exports PDF or CSV
- **E. Corporate enquiry:** Organizations → choose a service → Enquire (enquiry type pre-filled) → admin works the enquiry through New → Contacted → Consultation → Proposal Sent → Closed

## Roles

| Role | How to get it | Access |
|---|---|---|
| Guest | Not signed in | Browse the site, courses and store, take the EQ self-assessment, send enquiries |
| Individual | Self-register | Learn, buy, view own orders, certificates and EQ results |
| Employer | Self-register | Organisation, employees, assignments and reports for their own staff only |
| Trainer | Register, then an admin assigns courses by trainer email | Their assigned courses and the learners on them |
| Super Admin | Set `role: "Super Admin"` on the user document in the Firestore console (first admin only); after that, from Admin → Users | Everything |

Access is checked twice: the UI shows each role its own dashboard, and `firestore.rules` enforces the same limits on the server, so hiding a button is never the only protection.

## Architecture

```
lib/
  main.dart                  app entry, providers and the website shell (menu + page switcher)
  theme.dart                 brand colours, category visuals, ThemeData
  models/
    course.dart              Course, CourseModule, QuizQuestion (4 types), marking
    learning.dart            Enrolment, Organization, Employee, Assignment, Enquiry
    content.dart             ImpactStory, Article, Programme, Testimonial, story filtering
    product.dart, order.dart
  services/
    firestore_service.dart   every Firestore read and write (class Db)
    payment_service.dart     PaymentGateway interface + MockPaymentGateway
    pdf_service.dart         certificate, digital product, employer report, programme brochure
    csv_service.dart         CSV builder used by the employer export
    report_service.dart      department statistics for the employer report
    eq_assessment.dart       EQ statements, scoring and recommendations
    download*.dart           browser file download and mailto (web) with a stub elsewhere
    seed_data.dart, seed_content.dart   demo catalogue and site content
  state/                     AppState (auth, profile, "browsing as") and Cart, shared with Provider
  pages/
    site/                    public pages (home, about, services, organizations, programmes,
                             coaching, impact stories, insights, contact, auth) + shared site widgets
    learning/                catalogue, course detail, player, quiz, certificate, EQ assessment
    store/                   catalogue, product, cart, checkout, payment, orders, library
    dashboard/               learner, employer and trainer dashboards
    admin/                   admin portal, course editor, content tab
  widgets/
    ui.dart                  shared UI pieces (PageScaffold, Panel, StatusChip, StreamView, AppNav...)
    charts.dart              department performance bar chart
assets/images/               photographs (sources in assets/images/PHOTO_CREDITS.md)
test/                        unit and widget tests
```

State management uses **Provider**. `AppState` listens to Firebase Auth, loads the user's Firestore profile and remembers whether a visitor is browsing as an individual or an employer. `Cart` holds the basket and the pricing rules. Pages never call Firestore directly; they go through `Db`, which keeps every query in line with the security rules.

## Database (Cloud Firestore)

```mermaid
erDiagram
  USERS ||--o{ ORDERS : places
  USERS ||--o{ ENROLMENTS : has
  USERS ||--o| ORGANIZATIONS : "owns (employer)"
  USERS ||--o| EQ_RESULTS : takes
  ORGANIZATIONS ||--o{ EMPLOYEES : employs
  ORGANIZATIONS ||--o{ ASSIGNMENTS : creates
  ORGANIZATIONS ||--o{ ENROLMENTS : "sees (assigned)"
  COURSES ||--o{ ENROLMENTS : "enrolled in"
  COURSES ||--o{ ASSIGNMENTS : "assigned as"
  COURSES ||--|{ MODULES : contains
  COURSES ||--o{ QUESTIONS : "assessed by"
  COURSES ||--|| ANSWER_KEYS : "marked with"
  ORDERS ||--|{ ORDER_ITEMS : contains
  PRODUCTS ||--o{ ORDER_ITEMS : "sold as"
  USERS {
    string uid PK
    string name
    string email
    string role
    string status
    string phone
  }
  COURSES {
    string id PK
    string title
    string category
    string level
    number durationHours
    number price
    number rating
    string status
    string trainerEmail
    number passingScore
  }
  MODULES {
    string title
    string type
    string content
    number minutes
  }
  QUESTIONS {
    string question
    string type
    array options
  }
  ANSWER_KEYS {
    string courseId PK
    array keys
  }
  PRODUCTS {
    string id PK
    string title
    string type
    number price
    number stock
    string status
  }
  ORDERS {
    string id PK
    string orderNumber
    string userId FK
    number total
    string paymentStatus
    string status
    map shipping
  }
  ORDER_ITEMS {
    string productId FK
    string title
    string type
    number price
    number qty
  }
  ENROLMENTS {
    string id PK "uid_courseId"
    string userId FK
    string courseId FK
    string orgId FK
    string trainerEmail
    string source
    array completed
    number quizScore
    boolean passed
    string certificateId
  }
  ORGANIZATIONS {
    string id PK "owner uid"
    string name
    string registrationNo
    string industry
    string contactPerson
  }
  EMPLOYEES {
    string id PK
    string orgId FK
    string name
    string email
    string department
    string jobRole
    timestamp invitedAt
  }
  ASSIGNMENTS {
    string id PK
    string orgId FK
    string courseId FK
    array employeeEmails
    timestamp deadline
  }
  ENQUIRIES {
    string id PK
    string name
    string email
    string type
    string message
    string status
  }
  EQ_RESULTS {
    string userId PK
    map domainScores
    number overall
    timestamp takenAt
  }
  IMPACT_STORIES {
    string id PK
    string title
    string clientType
    string programme
    number participants
    string outcome
    array tags
  }
  ARTICLES {
    string id PK
    string title
    string category
    string type
    string body
    timestamp publishedAt
  }
  PROGRAMMES {
    string id PK
    string title
    string service
    string kind
    number price
    array modules
  }
  TESTIMONIALS {
    string id PK
    string quote
    string source
    string programme
  }
```

Modules, questions and order items are stored inside their parent document, because Firestore reads a whole course or order at once; the diagram still shows them as separate entities. The answer key for each course lives at `courses/{id}/private/answerKey`, apart from the public course document.

## Security rules in brief

| Collection | Read | Write |
|---|---|---|
| users | the user, admins | the user (name, phone, country, interests only), admins |
| courses | anyone if Published; the assigned trainer; admins | admins; the trainer can edit materials and questions |
| courses/{id}/private/answerKey | admins, the course trainer, learners enrolled on the course | admins, the course trainer |
| enrolments | the learner; the employer whose assignment created it; the course trainer; admins | the learner creates and updates progress; admins |
| employees | the owning employer, admins | the employer adds and may update invite, department and role |
| orders | the buyer, admins | the buyer creates; admins update |
| impactStories, articles, programmes, testimonials | anyone | admins |
| eqResults | the user, admins | the user |
| enquiries | admins | anyone can create; admins manage |

Self-registration can never create an administrator. Employer and trainer queries must filter on `orgId` or `trainerEmail`, otherwise the rules reject them.

## Setup

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.47 or newer) and run `flutter doctor`.
2. Clone the repository and install packages:
   ```
   git clone https://github.com/AkshithaKK/mt-alchemy.git
   cd mt-alchemy
   flutter pub get
   ```
3. Run on the web:
   ```
   flutter run -d chrome                         # or
   flutter run -d web-server --web-port 8080     # then open http://localhost:8080
   ```
4. Check and test: `flutter analyze` and `flutter test`.

The Firebase project (`mt-alchemy-client`) is already configured in `lib/firebase_options.dart`. To use a different project, run `flutterfire configure`.

## First-time data setup

1. Register an account, then in the Firebase console open Firestore → `users` → your document and set `role` to `Super Admin`.
2. Sign in again and open Dashboard → Overview → **Seed demo data**. This loads 4 courses, 6 products, 12 impact stories, 8 programmes, 7 articles and 6 testimonials. It is safe to run again.
3. Create demo accounts for each role. Link a trainer to a course by entering their email in the course editor.

## Deploying

```
flutter build web --release
firebase deploy --only hosting,firestore:rules
```

## Testing

`flutter test` runs 28 tests covering the cart pricing rules, every question type and mixed-quiz marking, loading older single-answer questions, keeping answers out of the public course document, CSV escaping (including formula injection), EQ scoring and reverse-worded items, impact story search and filters, department statistics, enrolment progress and two widget tests.

## Maintenance guide

**Everyday content (no code)**
- **Courses:** Admin → Courses → Create course or edit. Choose a question type for each assessment question. Set the status to Published to show the course.
- **Products:** Admin → Products. Draft products stay hidden.
- **Impact stories, Insights, programmes, testimonials:** Admin → Content. Pick the type at the top, then add, edit or delete. Changes show on the site immediately.
- **Users and roles:** Admin → Users. Deactivated users cannot sign in.

**After changing a course's trainer**, run Admin → Overview → **Backfill enrolment links** so existing learners appear on the new trainer's dashboard. The same button links enrolments created before November 2026 to their employer.

**Code changes**
- **Add a lesson content type** (for example audio): add a viewer to `moduleViewers` in `lib/pages/learning/course_player.dart` and the option to the module type list in `course_editor.dart`. The player itself does not change.
- **Add a question type:** add a constant to `QuestionType` in `lib/models/course.dart`, handle it in `QuizQuestion.isCorrect` and `correctAnswerText`, add an input in `quiz_page.dart` (`_responseInput`) and an editor field in `course_editor.dart` (`_answerFields`). Add a test in `test/features_test.dart`.
- **Add a content type to the Content tab:** create a model in `lib/models/content.dart`, a stream in `Db`, and one `_ContentType` entry (fields + stream) in `lib/pages/admin/content_tab.dart`. Add a read rule in `firestore.rules`.
- **Add a public page:** create it in `lib/pages/site/`, add a case to `_buildPage` in `main.dart` and an entry in `menu` (or a dropdown's children). Link to it from anywhere with `AppNav.go(context, 'Page name', arg: optionalPreset)`.
- **Go live with payments:** implement `PaymentGateway` in `lib/services/payment_service.dart` for a provider such as Stripe or Billplz and assign it to `paymentGateway`. Checkout, course enrolment and seat purchases already use this interface, so no page changes are needed. A real provider needs a server-side step (for example a Cloud Function on the Blaze plan) to confirm payments.
- **Change access rules:** edit `firestore.rules`, then `firebase deploy --only firestore:rules`. Keep `Db` queries filtered the same way the rules expect.
- **Change branding:** colours and theme are in `lib/theme.dart`; photos are in `assets/images/`.

**Backups:** export Firestore from the Google Cloud console (Firestore → Import/Export) before large changes, or use `gcloud firestore export`.

## Known limitations

- Payments run in test mode through `MockPaymentGateway`; no real money moves.
- Quiz marking happens in the browser. Answers are hidden from the public catalogue and only readable after enrolment, but a determined learner could still alter their own score. Server-side marking needs Cloud Functions (Blaze plan).
- Video lessons show a placeholder; uploading media to Firebase Storage is the next step.
- Employee invitations open the employer's own mail app; the platform does not send email itself.
- If an employee bought a course before their employer assigned it, that enrolment is not linked to the employer automatically.
- Impact stories use icons rather than workshop photos until MT Alchemy supplies images it is happy to publish.
