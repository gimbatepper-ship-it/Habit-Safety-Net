## Overview

This PR introduces the core smart contracts for the Habit-Safety-Net system, designed to prevent zero-days through minimal viable habit actions.

## Changes

### New Contracts

#### floor-action-engine.clar (263 lines)
Manages one-minute versions of each habit, enabling users to maintain streaks with minimal effort.

**Key Features:**
- Register habits with custom floor actions (1-3 minute duration)
- Track completion history for each habit
- Update floor action descriptions dynamically
- Activate/deactivate habits as needed
- Query user habits and completion statistics

**Public Functions:**
- `register-habit` - Create new habit with floor action
- `complete-floor-action` - Record floor action completion
- `update-floor-action` - Modify floor action description
- `deactivate-habit` / `reactivate-habit` - Toggle habit status

**Read-Only Functions:**
- `get-habit` - Retrieve habit details
- `get-completion` - Get specific completion record
- `get-total-habits` / `get-total-completions` - Global statistics
- `get-user-habit-count` - Count user's habits
- `is-owner` - Verify habit ownership

#### streak-protector.clar (373 lines)
Automatically suggests floor actions near midnight and protects streaks with grace periods.

**Key Features:**
- Track current and longest streaks
- Grace period of 24 blocks (~4 hours) past daily deadline
- Separate tracking for floor vs. full actions
- Customizable notification preferences
- Streak risk detection

**Public Functions:**
- `start-streak` - Begin tracking a new streak
- `record-floor-action` - Log floor action completion
- `record-full-action` - Log full habit completion
- `create-suggestion` - Add suggestion for user
- `toggle-notifications` - Enable/disable reminders
- `end-streak` - Stop tracking streak

**Read-Only Functions:**
- `get-streak` - Retrieve streak details
- `get-daily-action` - Check specific day's action
- `is-streak-at-risk` - Determine if streak needs attention
- `get-total-streaks` / `get-total-protected-days` - System stats
- `get-user-streak-count` - Count user's streaks

## Technical Details

### Design Decisions

1. **No Cross-Contract Dependencies**: Both contracts operate independently for simplicity and security
2. **Block-Height Based Timing**: Uses Stacks block height for all time calculations
3. **Grace Periods**: 24-block grace period provides flexibility without compromising streak integrity
4. **User-Centric**: All functions require proper authorization and ownership verification

### Data Structures

- **habits map**: Stores habit metadata and statistics
- **streaks map**: Tracks streak information and status
- **daily-actions map**: Records daily completion history
- **user-habit-list / user-streak-list**: Enables efficient user queries

### Constants

- `blocks-per-day`: u144 (~24 hours on Stacks)
- `grace-period-blocks`: u24 (~4 hours)
- Duration range: 1-3 minutes for floor actions

## Testing

Contracts pass `clarinet check` with zero errors:
```
✔ 2 contracts checked
```

## Security

- Owner-only access controls on all state-modifying functions
- Input validation on all user-provided data
- No external contract calls or trait dependencies
- Proper error handling with descriptive error codes

## Future Enhancements

Potential improvements for future iterations:
- Integration between contracts for automated suggestions
- Configurable grace period durations
- Reward mechanisms for consistent streak maintenance
- Social features for accountability partners

## Impact

This implementation provides the foundation for a zero-day prevention system that:
- Reduces barrier to maintaining habits
- Preserves momentum during difficult periods
- Tracks meaningful progress metrics
- Encourages sustainable habit formation
