# Agent templates: discussion with the owner (ended 2026-11-10)

Source of REQ-001. The owner's words are quoted; the rest is what was agreed.

## Why
- "After a couple releases the work seems to be very very slow. There also seems to be a similar problem with test
  bloat. I believe the review, planning and librarian processes seem to be ok, but I also have no way to know how much
  they improve."
- "Regarding 3d models, my main gripe is that it also takes very long with model doing a lot and a lot of checks."
- Priorities, in the owner's order: wall-clock time; 2–3 parallel workers; feel and tuning matter "only for some
  features"; ceremony may go.
- "I can make plan and then have the implementation time be hands-off for me. I also ideally would like to understand
  what is written and also avoid some llm known problem like reintroducing variables, spamming comments, making
  unreadable functions without any understanding level abstraction"
- Goal: "end this discussion with 2 templates for gamedev, one for making the game, the other for making art related
  assets for it, like 3d models and animations."

## Testing
- "tester is actually, not only redundant, but bloats tests even more. I think the reviewer should be given directives
  to actually watch out for fixing tests to make them green. I also think that we should aim to follow 80:20 rule"
- "making testing tools and running custom scenarios on the fly and only commiting regression test suite for 80:20"
- "We should probably write only 80:20 unit tests or even 90:10 [...] Maybe we could introduce tags to tests. [...] if
  test doesn't have a tag it doesn't run."
- "how about assigning tags be a reviewers choice"
- "we don't need to do drop, we can just leave it tagless, so it sort of serves as documentation."
- "We should probably have a cleanup where we remove unmarked tests after approving next release. We also should have
  some deterministic tool that tell us that tests at some point failed and probably some context around them. Probably
  if they fail the first time they were written it might be that the feature just wasnt implemented yet"

## Roster
- "would it make sense that we actually make fable do raw base implementation and then do a handoff to other models
  to continue, even for coding?"
- The owner's roster: foundation-worker (Fable), standard-worker (Sonnet), problem-solver (Opus), quick-scan-checker
  (Fable, "Does not run anything or check any logs/command output."), reviewer (Sonnet), planner (Opus), Librarian
  (Sonnet). "We could make make our ctxm templates that would sort of fill with assumption that these exist"
- Main: "we also need to have a "main" as the main session user interacts with. This is the leader. For each of
  template that has these, we also need to mention those in main."
- "Main would just note down requests and then we would have a dedicated planner to actually formulate it into plan.
  With main doing planning it has poluted context, no?"
- Fixes: "we should actually turn to problem solver for implementing fixes to whatever reviewer/checker find." Also
  "if we ever upon custom check, like game feel check or discovered bug during playsession(anything outside the
  plan), we do those with problem-solver." Agreed: after a fix, back to whoever found it; all findings go to the
  problem-solver ("Problem-solver").
- Reviewer: "there mostly for technical reviewer and should be quite lenient with requirements adherence. If something
  has been obviously skipped, then it's ok for it to point it out [...] If there are some big edge cases which might
  make it so that requirement cannot be fully filled [...] it should break and come back to main session for
  clarification."
- "main session should have it's own library of documents where it keeps a lot from user discussions."
- Planner: "from this document planner creates a list of potentially a lot of steps and separation into agents [...]
  but also we have general grouping verification task, which would replace those 80:20 tests inbetween. This means
  that we would actually have a lot of pointers on how to create a plan."
- "We no longer have leader as named, but instead have main, instead of creating plans it creates request document
  sets which could be quite long."
- Tester "Should probably stay, but if something is much more complex or caused issues before, the planner can decide
  that this step should have foundation worker create additional potential caselist [...] otherwise just small
  tester". Then: the checker writes the caselist ("Checker"), renamed **inspector** ("inspector is cool").
- Approval: "I would probably just approve the request set."
- Template sources live in ai-directives.

## Still open
- Commit the failure-history counts in the manifest, keep the raw run log local? (Recommended: yes.)
- Godot specifics (game-code); the art workflow (game-art).
