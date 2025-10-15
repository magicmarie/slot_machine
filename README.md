# Slot Machine Game

This application is a full-stack slot machine game built with Ruby on Rails 7, TailwindCSS, and Hotwire/Stimulus. Players start with a bank balance, pay an entry fee to play, roll the slot machine, and can cash out at any time. The game includes randomized rolls, progressive cheating logic when balances are high, and full transaction safety.

---

## Overview

Players: Each visitor is assigned a session-based player with a starting bank balance of 10 credits.

Games: Players can start a game by paying a 10-credit entry fee, which moves credits from the bank to the game balance.

Rolls: Each roll costs 1 credit, displays 3 slot symbols, and rewards the player if all symbols match.

Slot Symbols: 🍋 (10 credits), 🍊 (20 credits), 🍉 (30 credits), 🍒 (40 credits)

Cheating logic: For game balances ≥ 40, winning rolls may be re-rolled with a configurable chance.

Cash Out: Players can cash out any time, transferring the game balance back to their bank balance.

---

## Technologies Used

- Ruby on Rails 7
- PostgreSQL for database storage
- TailwindCSS for styling
- Hotwire / Stimulus for front-end interactions and animations
- RSpec-Rails for testing
- Secure session management with session tokens
- Rack Attack (optional) for rate-limiting roll requests

---

## Features
- Full transaction safety: all money operations (bank ↔ game) are wrapped in database transactions with row locks.
- Cheating logic: the game may re-roll high-balance winning rolls according to house rules.
- Persistent roll history: all rolls are stored in the database for auditing or analytics.
- Responsive front-end: simple, animated slots using Tailwind + Stimulus.

## Setup

First clone it to your local machine by running

```
https://github.com/magicmarie/slot_machine.git
cd slot_machine
```

Then install all the necessary dependencies and build the project

```
bundle install
```

## Setup database and seeds

At the terminal or console type:

```
rails reset_and_seed
```

## Starting/running the application

```
rails s
```

## Running tests

```
bundle exec rspec
```
