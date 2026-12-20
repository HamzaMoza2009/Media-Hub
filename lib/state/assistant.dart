import '../data/models.dart';
import 'app_state.dart';

/// The prototype's scripted assistant, answer for answer, from `aiReply` in
/// `js/app.js`. The replies keep the prototype's markup so the copy stays
/// identical; the chat bubble renders the same tags.
String srcLine(String text) => '<div class="src">$text</div>';

String aiReply(String q, Person u, AppState s) {
  final ql = q.toLowerCase();
  final scope = s.taskScope();
  final overdue = scope.where((t) => t.deadline.startsWith('Overdue')).toList();
  final mine = scope
      .where(
        (t) =>
            t.assignee == u.id || t.subtasks.any((sub) => sub.assignee == u.id),
      )
      .toList();
  // A member hears about their own work and the open pool only: another
  // member's task is not theirs to see, in an answer any more than in a list.
  final seesTeam = u.role == 'admin' || u.role == 'lead';

  if (u.role == 'guest' &&
      !(ql.contains('course') ||
          ql.contains('apply') ||
          ql.contains('module') ||
          ql.contains('join') ||
          ql.contains('team do'))) {
    return "I can help with the course and your application, but the team's work stays inside the team. Finish Media Team Foundations and the application opens.${srcLine('Guest access · course and application only')}";
  }

  if (ql.contains('overdue')) {
    if (u.role == 'admin') {
      return "Three tasks are past their date, one on each team.<ul>"
          "<li><b>Archive October footage</b> — Kareem, 2 days late</li>"
          "<li><b>Backdrop + lighting test</b> — Ali, 1 day late</li>"
          "<li><b>Book fair poster</b> — Salma, 1 day late</li></ul>"
          "Editing has the oldest one. Want me to nudge Kareem?${srcLine('Tasks · all teams · just now')}";
    }
    if (overdue.isEmpty) {
      if (!seesTeam) {
        final dueToday = scope
            .where((t) => t.deadline == 'Today' && t.status != 'done')
            .toList();
        final items = dueToday
            .take(2)
            .map(
              (t) =>
                  '<li><b>${t.title}</b> (${t.assignee == null ? 'open pool' : t.status == 'review' ? 'in review' : 'in progress'})</li>',
            )
            .join();
        return "Nothing of yours is overdue.${items.isEmpty ? '' : ' Due today:<ul>$items</ul>'}"
            "${srcLine('Tasks · ${s.teamName(u)} · just now')}";
      }
      return "Nothing of yours is overdue. Two things are due today:<ul>"
          "<li><b>Instagram carousel — semifinal result</b> (in review)</li>"
          "<li><b>Basketball gallery</b> (waiting on Nour)</li></ul>"
          "${srcLine('Tasks · ${s.teamName(u)} · just now')}";
    }
    final t = overdue.first;
    final who = seesTeam ? ' · ${s.person(t.assignee).firstName}' : '';
    return "${seesTeam ? 'One thing is overdue on your team' : 'One thing of yours is overdue'}:<ul>"
        "<li><b>${t.title}</b>$who · ${t.deadline.replaceFirst('Overdue ', '')} late, still ${t.status == 'done' ? 'done' : (t.status == 'review' ? 'in review' : 'in progress')}</li></ul>"
        "${seesTeam ? 'Two more are due today. Nothing else is slipping.' : 'Nothing else of yours is slipping.'}${srcLine('Tasks · ${s.teamName(u)} · just now')}";
  }

  if (ql.contains('sports day') || ql.contains('left on')) {
    final t = s.tasks.firstWhere((x) => x.id == 't1');
    // A member only hears about the subtasks they hold; the lead and the admin
    // see the whole tree.
    final visible = seesTeam
        ? t.subtasks
        : t.subtasks.where((sub) => sub.assignee == u.id).toList();
    if (visible.isEmpty) {
      return "Sports Day 2026 is a team job and none of its subtasks are yours.${srcLine('Sports Day 2026 · updated 12 min ago')}";
    }
    final left = visible.where((sub) => sub.status != 'done').toList();
    final doneCount = visible.where((sub) => sub.status == 'done').length;
    final items = left
        .map(
          (sub) =>
              '<li><b>${sub.title}</b> — ${s.person(sub.assignee).firstName}, ${sub.status == 'progress'
                  ? 'in progress'
                  : sub.status == 'review'
                  ? 'in review'
                  : 'not started'}</li>',
        )
        .join();
    // The closing line talks about the tree's blocker, which is other people's
    // work. A member gets a line about their own part instead.
    final mineLeft = left.where((sub) => sub.assignee == u.id).toList();
    final tail = seesTeam
        ? 'The photo grade is the blocker: the carousel and the reel both need those frames.'
        : mineLeft.isEmpty
        ? 'Nothing of it is waiting on you.'
        : mineLeft.every((sub) => sub.status == 'review')
        ? 'Your part is with the team lead for review.'
        : 'Your part is still in progress.';
    return "Sports Day is $doneCount of ${visible.length} done${seesTeam ? '' : ' on your part'}, due Monday. What is left:<ul>$items</ul>"
        "$tail${srcLine('Sports Day 2026 · updated 12 min ago')}";
  }

  if (ql.contains('caption')) {
    return "Try this for the semifinal carousel:<br><br>"
        "<b>“Semifinal. Won on the last possession. 🏀”</b><br>"
        "Slide 1: final score · Slide 2: the dunk frame · Slide 3: bench reaction · Slide 4: next match, Tuesday.<br><br>"
        "Keep it to one line and put the score in the image, not the caption.${srcLine('Drafted from Basketball semifinal gallery')}";
  }

  if (ql.contains('idea') || ql.contains('post')) {
    final lens = seesTeam
        ? '15s vertical of Mariam culling the sports day set'
        : '15s vertical of the sports day set';
    return "Three that fit this week:<ul>"
        "<li><b>Behind the lens</b> — $lens</li>"
        "<li><b>Score in 3 frames</b> — the winning basket as a photo sequence</li>"
        "<li><b>Crew call</b> — carousel of the three leads and what their team shot this term</li></ul>"
        "${srcLine('Based on 14 tasks this week')}";
  }

  if (ql.contains('course') || ql.contains('summar')) {
    return "Media Team Foundations is six short modules, about 52 minutes:<ul>"
        "<li><b>1–3</b> How the team works, framing and exposure, shooting for the edit</li>"
        "<li><b>4–5</b> Editing from assembly to first cut, design rules for school posts</li>"
        "<li><b>6</b> Delivery standards and file naming</li></ul>"
        "You are 3 of 6 through. Finish module 4 and the application unlocks.${srcLine('Course · Media Team Foundations')}";
  }

  if (ql.contains('apply') || ql.contains('join')) {
    return "Three things and you are done:<ul>"
        "<li>Finish the course (3 modules left)</li>"
        "<li>Pick a team: Design, Photo or Editing</li>"
        "<li>Attach two samples and a line on when you are free</li></ul>"
        "Miss Maha reviews on Sundays and replies either way.${srcLine('Applications · reviewed weekly')}";
  }

  if (ql.contains('who') || ql.contains('behind') || ql.contains('team')) {
    if (u.role == 'admin') {
      return "Behind this week: <b>Omar</b> (3 done, 1 overdue), <b>Nour</b> (2 done, nothing late), <b>Youssef</b> (1 done).<ul>"
          "<li>Design is the busiest: 4 open, one poster late</li>"
          "<li>Editing is the quietest: the archive task has sat 2 days</li></ul>"
          "Want a one-line note to the three leads?${srcLine('Tasks · 10 people · just now')}";
    }
    if (u.role == 'guest') {
      return "Three teams: Graphic Design (Omar), Photography (Nour) and Editing (Youssef), plus Miss Maha who runs the program. Guests see the course and their application until they join.${srcLine('Program · public view')}";
    }
    if (!seesTeam) {
      final open = mine.where((t) => t.status != 'done').toList();
      final items = open
          .take(4)
          .map(
            (t) =>
                '<li><b>${t.title}</b> — ${t.status == 'review' ? 'in review' : 'in progress'}</li>',
          )
          .join();
      return "Your part of ${s.teamName(u)} this week:<ul>$items</ul>"
          "Ask me for a status, a caption, or what is left on any task.${srcLine('Tasks · ${s.teamName(u)} · just now')}";
    }
    return "${s.teamName(u)} this week:<ul>"
        "<li><b>Omar</b> — Sports Day recap in progress</li>"
        "<li><b>Salma</b> — portraits in progress, backdrop in review</li>"
        "<li><b>Ziad</b> — carousel in review, due today</li></ul>"
        "${srcLine('Tasks · ${s.teamName(u)} · just now')}";
  }

  if (ql.contains('note') || ql.contains('draft')) {
    return "Draft to the three leads:<br><br>"
        "“Quick one — sports day pack goes out Monday. Photo grade first, then the reel and the carousel. Shout if anything is stuck.”<br><br>"
        "Want it shorter?${srcLine('Drafted by Media Hub')}";
  }

  final open = mine.where((t) => t.status != 'done').toList();
  final items = open
      .take(4)
      .map((t) => '<li><b>${t.title}</b> — ${t.deadline}</li>')
      .join();
  return "You have ${open.length} open task${open.length == 1 ? '' : 's'}${open.isEmpty ? '.' : ':'}<ul>$items</ul>"
      "Ask me for a status, a caption, or what is left on any task.${srcLine('Tasks · just now')}";
}

List<String> suggestions(Person u) {
  if (u.role == 'guest') {
    return [
      'What do I need to apply?',
      'What does the design team do?',
      'Summarise module 4',
    ];
  }
  if (u.role == 'admin') {
    return [
      'What is overdue?',
      'Draft a note to the leads',
      'Who has nothing late?',
    ];
  }
  return [
    'What’s left on Sports Day?',
    'Write a caption for the semifinal post',
    'Who’s on photo this week?',
  ];
}
