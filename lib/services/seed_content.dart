import '../models/content.dart';
import 'firestore_service.dart';

/// Starter content for the public pages. Impact stories are summarised from
/// the workshops listed in the MT Alchemy company profile (2026); participant
/// numbers come from that profile. Testimonials are participant feedback
/// reproduced from the profile's survey responses. Everything else is our own
/// writing and can be edited by an administrator in the Content tab.

const seedImpactStories = <String, ImpactStory>{
  'jkm-mindfulness': ImpactStory(
    order: 1,
    title: 'Slowing down with a welfare team',
    clientType: 'Community',
    programme: 'Mindfulness & Team Building',
    participants: 15,
    objective:
        'Give staff from JKM, who support families every day, a few hours to '
        'step away from case work and reconnect with themselves and each other.',
    activities:
        'Guided silent practice, short pauses between activities and quiet '
        'pair exercises that relied on presence rather than talk.',
    outcome:
        'Participants said they left feeling lighter and calmer, with clearer '
        'heads, and ready to go back to serving the community.',
    relatedService: 'Emotional Intelligence & Mindfulness',
    tags: ['Community', 'Mindfulness', 'Team Building'],
  ),
  'leadership-50': ImpactStory(
    order: 2,
    title: 'Problem solving as a team of fifty',
    clientType: 'Corporate',
    programme: 'Leadership & Team Building',
    participants: 50,
    objective:
        'Build problem-solving habits and encourage people to bring new ideas '
        'to shared challenges.',
    activities:
        'Hands-on group challenges that rotated leaders, followed by short '
        'debriefs on how each team made decisions.',
    outcome:
        'Teams practised thinking critically and working together, and left '
        'with a fresher way of approaching problems back at work.',
    relatedService: 'Team Building & Team Effectiveness',
    tags: ['Corporate', 'Leadership', 'Team Building'],
  ),
  'youth-leaders-10': ImpactStory(
    order: 3,
    title: 'Ten youth leaders learn to listen first',
    clientType: 'Youth',
    programme: 'Leadership & Communication Workshop',
    participants: 10,
    objective:
        'Prepare young leaders to communicate with empathy and lead as '
        'themselves rather than by title.',
    activities:
        'Self-awareness reflection, empathy role plays and feedback circles '
        'on how words and body language land with others.',
    outcome:
        'The group reported a better understanding of themselves and of '
        'empathic communication, which they linked to stronger teamwork.',
    relatedService: 'Leadership & Communication',
    tags: ['Youth', 'Leadership', 'Emotional Intelligence'],
  ),
  'educators-28': ImpactStory(
    order: 4,
    title: 'Expressive art for tired educators',
    clientType: 'Education',
    programme: 'Emotional Intelligence & Mindfulness',
    participants: 28,
    objective:
        'Help teachers release built-up stress so they have more capacity to '
        'support their students emotionally.',
    activities:
        'Mindfulness sessions combined with expressive art, giving people a '
        'non-verbal way to notice and let go of difficult feelings.',
    outcome:
        'Educators described feeling calmer and more connected to themselves, '
        'and better placed to encourage creativity and well-being in class.',
    relatedService: 'Emotional Intelligence & Mindfulness',
    tags: ['Education', 'Mindfulness', 'Emotional Intelligence'],
  ),
  'students-230': ImpactStory(
    order: 5,
    title: 'Emotional regulation for 230 students',
    clientType: 'Education',
    programme: 'Emotional Intelligence Workshop',
    participants: 230,
    objective:
        'Give a large student audience simple tools to recognise and manage '
        'their emotions.',
    activities:
        'An interactive awareness talk with quick self-check exercises that '
        'students could repeat on their own.',
    outcome:
        'Students gained words for what they feel, fewer impulsive reactions '
        'and better focus in class.',
    relatedService: 'Emotional Intelligence & Mindfulness',
    tags: ['Education', 'Youth', 'Emotional Intelligence'],
  ),
  'students-40': ImpactStory(
    order: 6,
    title: 'A smaller group, deeper practice',
    clientType: 'Education',
    programme: 'Emotional Intelligence Workshop',
    participants: 40,
    objective:
        'Follow the awareness talk format with more time for hands-on '
        'practice in a smaller group.',
    activities:
        'Talk plus small-group activities where students practised naming and '
        'calming emotions in everyday school situations.',
    outcome:
        'Students built resilience for daily challenges and reported better '
        'concentration and emotional clarity.',
    relatedService: 'Emotional Intelligence & Mindfulness',
    tags: ['Education', 'Youth', 'Emotional Intelligence'],
  ),
  'puberty-25': ImpactStory(
    order: 7,
    title: 'Puberty 101: confidence in a changing body',
    clientType: 'Education',
    programme: 'Emotional Intelligence Workshop',
    participants: 25,
    objective:
        'Explain the physical changes of puberty and how they affect thoughts, '
        'feelings and self-confidence.',
    activities: 'A workshop with open questions, small-group discussion and reflection.',
    outcome:
        'Students left with a healthier view of their bodies and more '
        'self-acceptance.',
    relatedService: 'Emotional Intelligence & Mindfulness',
    tags: ['Education', 'Youth', 'Emotional Intelligence'],
  ),
  'puberty-350': ImpactStory(
    order: 8,
    title: 'Puberty 101 for a full school hall',
    clientType: 'Education',
    programme: 'Emotional Intelligence Engagement',
    participants: 350,
    objective: 'Bring the Puberty 101 message to a whole school cohort at once.',
    activities: 'A large-format talk designed to keep a big audience engaged.',
    outcome:
        'Students gained a clearer and calmer understanding of the changes '
        'they are going through.',
    relatedService: 'Emotional Intelligence & Mindfulness',
    tags: ['Education', 'Youth'],
  ),
  'puberty-180': ImpactStory(
    order: 9,
    title: 'Puberty 101, second school',
    clientType: 'Education',
    programme: 'Emotional Intelligence Engagement',
    participants: 180,
    objective: 'Repeat the Puberty 101 talk for another school community.',
    activities: 'Talk with question time and practical reassurance.',
    outcome: 'Students felt more confident and accepting of themselves.',
    relatedService: 'Emotional Intelligence & Mindfulness',
    tags: ['Education', 'Youth'],
  ),
  'leadership-180': ImpactStory(
    order: 10,
    title: 'Student leaders who speak up',
    clientType: 'Education',
    programme: 'Leadership Workshop',
    participants: 180,
    objective:
        'Help students work well in teams, express themselves with confidence '
        'and tackle challenges creatively.',
    activities: 'Team tasks, presentation practice and creative challenges.',
    outcome:
        'Students became more proactive, more confident in decisions and more '
        'willing to share ideas in group settings.',
    relatedService: 'Leadership & Communication',
    tags: ['Education', 'Youth', 'Leadership', 'Team Building'],
  ),
  'youth-single-mothers': ImpactStory(
    order: 11,
    title: 'Self-compassion for youth and single mothers',
    clientType: 'NGO',
    programme: 'Mindfulness Workshop',
    participants: 44,
    objective:
        'Support 30 young people facing bullying and family pressure, and a '
        'community of 14 single mothers, in processing difficult emotions.',
    activities:
        'Mindfulness practice, guided reflection and expressive exercises in a '
        'safe group setting.',
    outcome:
        'Participants learned ways to release loneliness and treat themselves '
        'with more compassion.',
    relatedService: 'Emotional Intelligence & Mindfulness',
    tags: ['NGO', 'Community', 'Youth', 'Mindfulness'],
  ),
  'children-creativity': ImpactStory(
    order: 12,
    title: 'Storytelling and art with young children',
    clientType: 'Community',
    programme: 'Mindfulness Workshop',
    participants: 15,
    objective: "Nurture children's creativity, confidence and self-expression.",
    activities: 'Expressive art, role play and storytelling.',
    outcome:
        'Children shared ideas and feelings openly in a safe, supportive space.',
    relatedService: 'Emotional Intelligence & Mindfulness',
    tags: ['Community', 'Youth', 'Mindfulness'],
  ),
};

const seedProgrammes = <String, Programme>{
  'calm-under-pressure': Programme(
    order: 1,
    title: 'Calm Under Pressure',
    service: 'Emotional Intelligence & Mindfulness',
    description:
        'A practical day on noticing stress early and choosing a steadier '
        'response. Teams practise short mindfulness routines they can use '
        'between meetings, not just on retreat.',
    objectives: [
      'Recognise early signs of stress in yourself and others',
      'Use a two-minute reset routine during the workday',
      'Hold difficult conversations without escalating',
    ],
    audience: 'Teams under sustained workload, customer-facing staff',
    duration: '1 day (7 hours)',
    participants: '10 to 30 per session',
    deliveryMode: 'In person or hybrid',
    modules: [
      'How stress shows up at work',
      'The pause routine',
      'Mindful listening',
      'Building a team reset habit',
    ],
  ),
  'empathetic-leadership-lab': Programme(
    order: 2,
    title: 'Empathetic Leadership Lab',
    service: 'Leadership & Communication',
    description:
        'Two days for managers who want people to bring their best to work. '
        'We work on listening, feedback and leading through change, using '
        'real situations the group brings into the room.',
    objectives: [
      'Give feedback that is clear and kind',
      'Coach rather than instruct in one-to-ones',
      'Lead a team through uncertainty',
    ],
    audience: 'New and mid-level managers, team leads',
    duration: '2 days',
    participants: '8 to 20',
    deliveryMode: 'In person',
    modules: [
      'Self-awareness for leaders',
      'Listening that builds trust',
      'Feedback conversations',
      'Leading change',
      'Personal leadership plan',
    ],
  ),
  'wellbeing-check': Programme(
    order: 3,
    title: 'Workplace Well-being Check',
    service: 'Organization Well-being Assessment',
    description:
        'A structured look at how your people are really doing. We combine an '
        'anonymous survey with small focus groups and give leadership a '
        'plain-language report with priorities.',
    objectives: [
      'Measure engagement, stress and burnout risk',
      'Hear what is behind the numbers',
      'Agree three practical priorities',
    ],
    audience: 'HR and leadership teams',
    duration: '4 to 6 weeks',
    participants: 'Whole organisation',
    deliveryMode: 'Online survey plus on-site focus groups',
    modules: [
      'Scoping meeting',
      'Anonymous survey',
      'Focus groups',
      'Findings workshop',
    ],
  ),
  'trust-in-action': Programme(
    order: 4,
    title: 'Trust in Action Team Day',
    service: 'Team Building & Team Effectiveness',
    description:
        'Team building with a purpose. Activities are chosen to surface how the '
        'team actually works together, then we debrief so the lessons carry '
        'back into the office.',
    objectives: [
      'Build trust across roles and departments',
      'Practise shared problem solving',
      'Agree team working norms',
    ],
    audience: 'Intact teams and cross-functional groups',
    duration: 'Half day or full day',
    participants: '15 to 60',
    deliveryMode: 'In person, indoor or outdoor',
    modules: ['Warm-up and check-in', 'Team challenges', 'Debrief', 'Team charter'],
  ),
  'purpose-days': Programme(
    order: 5,
    title: 'Purpose Days',
    service: 'CSR & ESG',
    description:
        'We plan and facilitate community engagement days that match your '
        'company values, with reflection built in so staff see the link '
        'between the work and their own sense of purpose.',
    objectives: [
      'Connect staff with a local community cause',
      'Support ESG reporting with a meaningful activity',
      'Strengthen team pride and belonging',
    ],
    audience: 'Organisations with CSR or ESG goals',
    duration: '1 day',
    participants: '20 to 80',
    deliveryMode: 'On site with a community partner',
    modules: ['Partner briefing', 'Community activity', 'Reflection circle'],
  ),
  'tailored-programme': Programme(
    order: 6,
    title: 'Tailored Programme',
    service: 'Customized Programmes',
    description:
        'Not every team fits a standard workshop. We design a programme around '
        'your workforce, whether that means mixed generations, shift workers, '
        'multilingual teams or a specific change you are going through.',
    objectives: [
      'Address the challenge you actually have',
      'Fit the format to your people and schedule',
      'Measure what changed afterwards',
    ],
    audience: 'Any organisation',
    duration: 'Agreed with you',
    participants: 'Flexible',
    deliveryMode: 'In person, online or hybrid',
    modules: ['Discovery call', 'Programme design', 'Delivery', 'Follow-up review'],
  ),
  'eq-foundations-public': Programme(
    order: 7,
    title: 'EQ Foundations Public Workshop',
    service: 'Emotional Intelligence & Mindfulness',
    kind: 'Public',
    price: 350,
    description:
        'An open-enrolment day for individuals who want to understand their '
        'emotions and use them well at work and at home.',
    objectives: [
      'Understand the four areas of emotional intelligence',
      'Identify your own triggers',
      'Leave with a personal practice plan',
    ],
    audience: 'Individuals, professionals and career changers',
    duration: '1 day',
    participants: 'Up to 25',
    deliveryMode: 'In person, Klang Valley',
    modules: ['What EQ means', 'Triggers', 'Pause routine', 'Practice plan'],
  ),
  'mindful-leader-masterclass': Programme(
    order: 8,
    title: 'Mindful Leader Masterclass',
    service: 'Leadership & Communication',
    kind: 'Public',
    price: 280,
    description:
        'A half-day masterclass for team leads who want to stay focused and '
        'make steady decisions when the pressure is on.',
    objectives: [
      'Use attention practices in a busy day',
      'Listen without rushing to fix',
      'Make decisions from a calmer place',
    ],
    audience: 'Team leads and supervisors',
    duration: 'Half day',
    participants: 'Up to 20',
    deliveryMode: 'Online (live)',
    modules: ['Attention at work', 'Mindful listening', 'Steady decisions'],
  ),
};

final seedArticles = <String, Article>{
  'naming-emotions': Article(
    title: 'Why naming an emotion calms it down',
    category: 'Emotional Intelligence',
    summary:
        'A one-word label can take the heat out of a reaction. Here is how to '
        'build the habit.',
    readMinutes: 4,
    publishedAt: DateTime(2026, 10, 6),
    body: 'Most of us were taught to push through feelings at work. The '
        'trouble is that ignored emotions do not disappear; they leak out as '
        'short replies, missed details or a sudden lack of energy.\n\n'
        'Putting a feeling into one word, such as "frustrated", "anxious" or '
        '"disappointed", gives you a small gap between what happened and what '
        'you do next. In that gap you can choose.\n\n'
        'Try this for a week. Each time you notice a strong reaction, pause '
        'and name it silently. Do not judge it or explain it. Just name it. '
        'Most people find the reaction softens within a few seconds, and over '
        'time they start to spot patterns: the same meeting, the same kind of '
        'email, the same time of day.\n\n'
        'Those patterns are where real change starts.',
  ),
  'feedback-that-lands': Article(
    title: 'Feedback that lands: a guide for new managers',
    category: 'Leadership',
    type: 'Guide',
    summary:
        'A simple four-part structure for feedback that is honest without '
        'being harsh.',
    readMinutes: 6,
    publishedAt: DateTime(2026, 10, 20),
    body: 'New managers often swing between saying nothing and saying too '
        'much. A clear structure helps.\n\n'
        '1. Situation: describe when and where, briefly.\n'
        '2. Behaviour: say what you saw or heard, not what you assume.\n'
        '3. Impact: explain the effect on the work, the team or you.\n'
        '4. Next step: ask what they think, then agree one change.\n\n'
        'Keep it short and keep it private. If you notice yourself getting '
        'tense before the conversation, use the pause routine first: stop, '
        'breathe, name the feeling, then choose your opening line.\n\n'
        'Feedback lands best when the person already trusts that you are on '
        'their side, so give specific positive feedback often too.',
  ),
  'two-minute-reset': Article(
    title: 'The two-minute reset between meetings',
    category: 'Mindfulness',
    type: 'Resource',
    summary: 'A short routine you can do at your desk with no app and no special space.',
    readMinutes: 3,
    publishedAt: DateTime(2026, 11, 3),
    body: 'Back-to-back meetings leave no time to recover. This routine takes '
        'two minutes.\n\n'
        'First 30 seconds: put both feet on the floor and notice the chair '
        'supporting you.\n'
        'Next 60 seconds: breathe in for four counts and out for six. Longer '
        'out-breaths tell the body it is safe to settle.\n'
        'Last 30 seconds: ask yourself what the next meeting needs from you, '
        'in one sentence.\n\n'
        'Print this out or save it as a phone note. The value comes from doing '
        'it often, not from doing it perfectly.',
  ),
  'listening-not-fixing': Article(
    title: 'Listening without jumping to fix',
    category: 'Communication',
    summary:
        'When someone brings you a problem, the most useful first move is '
        'often to say less.',
    readMinutes: 4,
    publishedAt: DateTime(2026, 11, 10),
    body: 'Many of us show care by solving problems quickly. But when a '
        'colleague is upset, an early solution can feel like being brushed '
        'off.\n\n'
        'Before offering advice, try reflecting back what you heard: "So the '
        'deadline moved and nobody told you." Then ask one open question: '
        '"What would help most right now?"\n\n'
        'Often the answer is not what you expected. Sometimes people only want '
        'to be heard. When they do want help, they are far more open to it once '
        'they feel understood.',
  ),
  'quiet-quitting': Article(
    title: 'What quiet quitting is really telling you',
    category: 'Workplace',
    summary:
        'Disengagement is usually a signal about the environment, not just the '
        'individual.',
    readMinutes: 5,
    publishedAt: DateTime(2026, 11, 17),
    body: 'When people do the minimum, it is tempting to treat it as a '
        'motivation problem. In our experience it is more often a sign that '
        'something in the team has stopped working: unclear priorities, '
        'feedback that only flows one way, or managers too stretched to '
        'notice.\n\n'
        'Start with curiosity rather than policy. Ask small groups what makes '
        'a good week and a bad week. Look for the gap between what leaders '
        'think is happening and what staff describe.\n\n'
        'An organisational well-being check can make that picture clearer, but '
        'even a few honest conversations will tell you where to begin.',
  ),
  'career-crossroads': Article(
    title: 'At a career crossroads? Start with your values',
    category: 'Personal Development',
    type: 'Guide',
    summary: 'Three reflection questions to bring clarity before a big career decision.',
    readMinutes: 5,
    publishedAt: DateTime(2026, 11, 24),
    body: 'Career decisions often get stuck on pay, title and what others will '
        'think. Values give you a steadier compass.\n\n'
        'Spend twenty minutes with these questions:\n'
        '1. When did work last feel deeply satisfying? What were you doing?\n'
        '2. What drained you most in the past year, and why?\n'
        '3. If nobody else would ever know, what would you choose?\n\n'
        'Look for words that repeat in your answers. They point to what '
        'matters to you. Bring them into conversations with a mentor or '
        'coach, and test each option against them.',
  ),
  'culture-from-inside': Article(
    title: 'Culture is built from the inside out',
    category: 'Organizational Development',
    summary: 'Policies set the frame, but daily behaviour is what people experience as culture.',
    readMinutes: 4,
    publishedAt: DateTime(2026, 11, 28),
    body: 'A values poster does not change how a Monday meeting feels. What '
        'changes culture is a steady pattern of small behaviours: how leaders '
        'react to bad news, whether people are thanked, whether mistakes are '
        'discussed openly.\n\n'
        'That is why we work on both the system and the people in it. '
        'Processes make good behaviour easier; self-aware people make it '
        'real. Neither works well alone.',
  ),
};

/// Participant feedback reproduced from MT Alchemy's programme surveys.
const seedTestimonials = <String, Testimonial>{
  't1': Testimonial(
    order: 1,
    quote:
        'The trainer was very well-prepared and explained the content clearly '
        'with real-life examples. She also encouraged participation, which made '
        'the session more engaging and interactive.',
    source: 'Workshop participant',
    programme: 'Leadership & Communication',
  ),
  't2': Testimonial(
    order: 2,
    quote:
        'To be a leader, we have to empathize with others through our words, '
        'actions, and body language. Being who we truly are is completely fine, '
        'as long as we do not hide ourselves just to please others.',
    source: 'Youth leader',
    programme: 'Leadership & Communication',
  ),
  't3': Testimonial(
    order: 3,
    quote: 'All were good as it is a reminder to connect with myself.',
    source: 'Programme participant',
    programme: 'Mindfulness',
  ),
  't4': Testimonial(
    order: 4,
    quote:
        'It was a good experience to discover this mindfulness program. '
        'Something new but surely works for everyone.',
    source: 'Programme participant',
    programme: 'Mindfulness',
  ),
  't5': Testimonial(
    order: 5,
    quote: 'I learned the importance of empathic communication.',
    source: 'Youth leader',
    programme: 'Leadership & Communication',
  ),
  't6': Testimonial(
    order: 6,
    quote: 'Thanks for such a fruitful and nice day.',
    source: 'Programme participant',
    programme: 'Mindfulness',
  ),
};

/// Writes all starter content. Returns the number of documents written.
Future<int> seedSiteContent() async {
  var n = 0;
  for (final e in seedImpactStories.entries) {
    await Db.col('impactStories').doc(e.key).set(e.value.toMap());
    n++;
  }
  for (final e in seedProgrammes.entries) {
    await Db.col('programmes').doc(e.key).set(e.value.toMap());
    n++;
  }
  for (final e in seedArticles.entries) {
    await Db.col('articles').doc(e.key).set(e.value.toMap());
    n++;
  }
  for (final e in seedTestimonials.entries) {
    await Db.col('testimonials').doc(e.key).set(e.value.toMap());
    n++;
  }
  return n;
}
