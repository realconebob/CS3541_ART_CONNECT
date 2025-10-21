# Ulysses Pact

## Context

A Ulysses pact is a contract made now to protect from spurious future decisions. It's name in inspired by Odysseus' encounter with the Sirens in The Odyssey: Coming across a group of sirens and wanting to hear their song, but knowing that doing so would be certain death, Odysseus made a pact with his men to tie him to the ship's mast and prevent him from breaking free. Upon hearing the song, Odysseus went temporarily mad and tried to break free, but his men kept their promise and restrained him, preventing Odysseus' death. This document's purpose is similar, to define a set of rules, a pact, to which we follow in order to prevent chaos down the line

## Basic Rules

- Text should, in general, be considered immutable. Specifically, text that has already been committed must not be edited, but added onto. This way it's easy to see what we were doing in the past, and why we may not be doing it anymore
  - The only notable exception to this rule pertains to purely informational content, such as the explanation of what a Ulysses Pact is. Rules and documentation mustn't be edited unless it absolutely can not be helped
    - To do this, add another level of indentation when writing the addition, such as how this text is indented off the prior

- A commit or set of commits must only be considered valid if they adhere to these rules and their exceptions. If a commit does not fit validity requirements, it must be updated to fit, or these rules must be appended with an exception and explanation as to why the exception is necessary
  - Note: not every "rule" is strictly a "rule". "Should" implies that something *should* be done, if possible, but if not, no big deal. "Must", however, is non-negotiable

## Git

- Main Branch Protection: The main branch must not be directly committed to, but rather have pull requests merge branches into it. Luckily, Dr. Willemsen has done this for us. Currently, 2 members need to approve the PR before it can be merged

- Development Branch: Working but untested code changes should be merged into "dev", so that that they can be tested

- Main Merging: Main must only ever merge dev, and only after the code in dev has been reasonably tested
  - An exception may be granted to non-code changes, such as changes to this file or API credentials

- Feature branches: New features must be developed in a separate feature branch

- Dev merging: Dev should only ever merge feature branches
  - If, for some reason, dev gets out of sync with main (which it shouldn't, as main is downstream from dev), merging main into dev is allowed. This, however, should be avoided because if it is necessary, the git branching flow has been broken

- Unit testing: The functions of a class must be unit tested before being considered valid merge targets for main. If a class is complete, and functional, but untested, it should be merged into dev
  - Complete code coverage is not necessary. If the team deems some set of tests good enough for a merge into main, it's good enough for the merge

## Coding

- Take Advantage of Flutter: Before implementing a new widget, check the [Flutter Docs](https://docs.flutter.dev/) first to see if there's something that already does what you want. If someone has already done the work for us, then there's no reason to do it again

- AI Usage:
  - AI must not write business logic
  - AI may, according with school policy/class policy, write widgets
    - If you do this, it must be documented in some fashion, and you should be able to explain what the code does when asked. No, you can not use the AI's explanation of what it does, you personally need to be able to verify that the behavior is correct

- Style guide:
  - Classes must follow `CapitalCase`
  - Class variables and members must follow `camelCase`
  - All members and functions that can be made private must be, denoted by a `_` prefix
  - Constants must follow `CONSTANT_CASE`

- Conventions:
  - Avoid nullable variables when possible
  - Do not use global variables
    - An exception may be made if and only if you can explain why there is no better way to do whatever you're trying to do without the use of a global
  - Do not use [Magic Numbers](https://en.wikipedia.org/wiki/Magic_number_(programming))
    - A number is not magical if its meaning immediately obvious
