# WP-CLI Users, Roles, and Capabilities Reference

Complete reference for user management, role administration, capability control, and super admin operations via WP-CLI.

## WordPress Default Roles

| Role | Description | Key Capabilities |
|------|-------------|------------------|
| `administrator` | Full access to all administration features | manage_options, install_plugins, edit_users, all capabilities |
| `editor` | Manage and publish all content including other users' posts | publish_pages, edit_others_posts, manage_categories, moderate_comments |
| `author` | Publish and manage their own posts | publish_posts, edit_published_posts, upload_files, delete_published_posts |
| `contributor` | Write and manage their own posts but cannot publish | edit_posts, delete_posts, read (no publish, no upload) |
| `subscriber` | Read-only access with profile management | read (can only manage their own profile) |

## wp user

Manages WordPress users: creation, deletion, updates, roles, capabilities, sessions, application passwords, and metadata.

### wp user create

Creates a new user.

```
wp user create <user-login> <user-email> [--role=<role>] [--user_pass=<password>]
    [--user_registered=<yyyy-mm-dd-hh-ii-ss>] [--display_name=<name>]
    [--user_nicename=<nice-name>] [--user_url=<url>] [--nickname=<nickname>]
    [--first_name=<first>] [--last_name=<last>] [--description=<bio>]
    [--rich_editing=<true|false>] [--send-email] [--porcelain]
```

| Option | Description |
|--------|-------------|
| `<user-login>` | User login name (required) |
| `<user-email>` | User email address (required) |
| `--role=<role>` | User role. Default: default role from settings (usually subscriber) |
| `--user_pass=<password>` | User password. Auto-generated if omitted |
| `--user_registered=<date>` | Registration date in `yyyy-mm-dd-hh-ii-ss` format |
| `--display_name=<name>` | Display name |
| `--user_nicename=<nice>` | URL-friendly name (slug) |
| `--user_url=<url>` | User website URL |
| `--nickname=<nickname>` | User nickname |
| `--first_name=<first>` | First name |
| `--last_name=<last>` | Last name |
| `--description=<bio>` | Biographical info |
| `--rich_editing=<bool>` | Enable visual editor (true/false) |
| `--send-email` | Send the new user a notification email |
| `--porcelain` | Output only the new user ID |

```bash
# Create a basic subscriber
wp user create johndoe john@example.com

# Create an administrator with a specific password
wp user create admin admin@example.com --role=administrator --user_pass=SecureP@ss123

# Create user with full profile details
wp user create jsmith jane@example.com --role=editor \
  --first_name=Jane --last_name=Smith --display_name="Jane Smith" \
  --description="Senior editor" --send-email

# Create user and capture the ID
NEW_USER_ID=$(wp user create testuser test@example.com --porcelain)
echo "Created user ID: $NEW_USER_ID"

# Create user with specific registration date
wp user create backdated old@example.com --user_registered="2020-01-15-09-30-00"
```

### wp user list

Lists all users.

```
wp user list [--role=<role>] [--role__in=<role-list>] [--role__not_in=<role-list>]
    [--field=<field>] [--fields=<fields>] [--format=<format>]
    [--include=<ids>] [--exclude=<ids>] [--orderby=<field>] [--order=<asc|desc>]
    [--number=<count>] [--offset=<offset>] [--search=<term>]
    [--search_columns=<columns>]
```

| Option | Description |
|--------|-------------|
| `--role=<role>` | Filter by exact role |
| `--role__in=<roles>` | Filter by any of the listed roles (comma-separated) |
| `--role__not_in=<roles>` | Exclude users with any of the listed roles |
| `--field=<field>` | Output a single field |
| `--fields=<fields>` | Comma-separated list of fields to display |
| `--format=<format>` | Output format: table, csv, json, yaml, ids, count |
| `--include=<ids>` | Limit to specific user IDs (comma-separated) |
| `--exclude=<ids>` | Exclude specific user IDs |
| `--orderby=<field>` | Sort field: ID, display_name, user_login, user_email, user_registered |
| `--order=<order>` | Sort direction: asc, desc |
| `--number=<count>` | Maximum number of users to return |
| `--offset=<offset>` | Number of users to skip |
| `--search=<term>` | Search users by keyword |
| `--search_columns=<cols>` | Columns to search: user_login, user_email, user_nicename, user_url, display_name |

Available fields: `ID`, `user_login`, `display_name`, `user_email`, `user_registered`, `roles`, `user_pass`, `user_nicename`, `user_url`, `user_activation_key`, `user_status`.

```bash
# List all users (default table format)
wp user list

# List administrators only
wp user list --role=administrator

# List editors and authors
wp user list --role__in=editor,author

# List everyone except subscribers
wp user list --role__not_in=subscriber

# Specific fields in CSV format
wp user list --fields=ID,user_login,user_email,roles --format=csv

# Search for users
wp user list --search="*@example.com" --search_columns=user_email

# Get just the IDs of subscribers
wp user list --role=subscriber --format=ids

# Count administrators
wp user list --role=administrator --format=count

# Recent registrations, ordered by date descending
wp user list --orderby=user_registered --order=desc --number=20

# JSON output for scripting
wp user list --format=json --fields=ID,user_login,user_email,roles

# Paginated listing
wp user list --number=50 --offset=100
```

### wp user delete

Deletes one or more users.

```
wp user delete <user>... [--network] [--reassign=<user-id>] [--yes]
```

| Option | Description |
|--------|-------------|
| `<user>...` | User ID, login, or email. Accepts multiple values |
| `--network` | Delete the user from the entire multisite network |
| `--reassign=<user-id>` | Reassign deleted user's posts to this user ID |
| `--yes` | Skip confirmation prompt |

```bash
# Delete user by ID and reassign content to user 1
wp user delete 42 --reassign=1

# Delete user by login
wp user delete johndoe --reassign=1 --yes

# Delete multiple users
wp user delete 10 11 12 --reassign=1 --yes

# Delete all subscribers and reassign their content
wp user list --role=subscriber --format=ids | xargs wp user delete --reassign=1 --yes

# Network-wide deletion (multisite)
wp user delete 42 --network --reassign=1 --yes

# Delete user without reassigning content (content will be orphaned - DANGEROUS)
wp user delete 42 --yes
```

### wp user update

Updates one or more existing users.

```
wp user update <user>... [--user_pass=<password>] [--user_nicename=<nice>]
    [--user_url=<url>] [--user_email=<email>] [--display_name=<name>]
    [--nickname=<nickname>] [--first_name=<first>] [--last_name=<last>]
    [--description=<bio>] [--rich_editing=<bool>] [--comment_shortcuts=<bool>]
    [--admin_color=<scheme>] [--use_ssl=<bool>] [--user_registered=<date>]
    [--role=<role>] [--skip-email]
```

| Option | Description |
|--------|-------------|
| `<user>...` | User ID, login, or email. Accepts multiple values |
| `--user_pass=<password>` | New password |
| `--user_nicename=<nice>` | URL-friendly name |
| `--user_url=<url>` | User website URL |
| `--user_email=<email>` | New email address |
| `--display_name=<name>` | Display name |
| `--nickname=<nickname>` | Nickname |
| `--first_name=<first>` | First name |
| `--last_name=<last>` | Last name |
| `--description=<bio>` | Biographical info |
| `--rich_editing=<bool>` | Enable visual editor |
| `--comment_shortcuts=<bool>` | Enable keyboard shortcuts for comments |
| `--admin_color=<scheme>` | Admin color scheme |
| `--use_ssl=<bool>` | Force SSL for admin |
| `--user_registered=<date>` | Registration date |
| `--role=<role>` | Set user role |
| `--skip-email` | Do not send email notification for email changes |

```bash
# Update display name
wp user update 42 --display_name="John Doe"

# Change user email (suppressing notification)
wp user update johndoe --user_email=newemail@example.com --skip-email

# Update password
wp user update admin --user_pass=NewSecureP@ss456

# Update multiple fields at once
wp user update 42 --first_name=John --last_name=Doe --description="Updated bio" --user_url=https://johndoe.com

# Change role via update
wp user update 42 --role=editor

# Bulk update: set admin color scheme for all administrators
wp user list --role=administrator --format=ids | xargs wp user update --admin_color=midnight
```

### wp user get

Gets details about a user.

```
wp user get <user> [--field=<field>] [--fields=<fields>] [--format=<format>]
```

| Option | Description |
|--------|-------------|
| `<user>` | User ID, login, or email |
| `--field=<field>` | Get a single specific field |
| `--fields=<fields>` | Comma-separated list of fields |
| `--format=<format>` | Output format: table, csv, json, yaml |

```bash
# Get full user details
wp user get admin

# Get user by email
wp user get admin@example.com

# Get specific field
wp user get 42 --field=user_email

# JSON output
wp user get admin --format=json

# Specific fields
wp user get 42 --fields=ID,user_login,user_email,roles
```

### wp user exists

Verifies whether a user exists.

```
wp user exists <id>
```

Returns exit code 0 if the user exists, 1 if not.

```bash
# Check if user ID 42 exists
wp user exists 42 && echo "User exists" || echo "User not found"

# Use in scripts
if wp user exists 42 2>/dev/null; then
  wp user get 42
fi
```

### wp user generate

Generates dummy users for testing.

```
wp user generate [--count=<number>] [--role=<role>] [--format=<format>]
```

| Option | Description |
|--------|-------------|
| `--count=<number>` | Number of users to generate. Default: 100 |
| `--role=<role>` | Role to assign generated users. Default: default role |
| `--format=<format>` | Output format: progress, ids |

```bash
# Generate 100 subscribers (default)
wp user generate

# Generate 50 editors
wp user generate --count=50 --role=editor

# Generate 10 authors and get their IDs
wp user generate --count=10 --role=author --format=ids
```

### wp user import-csv

Imports users from a CSV file.

```
wp user import-csv <file> [--send-email] [--skip-update]
```

| Option | Description |
|--------|-------------|
| `<file>` | Path to CSV file or URL |
| `--send-email` | Send notification emails to new users |
| `--skip-update` | Do not update existing users (only create new) |

CSV format requires columns: `user_login`, `user_email`. Optional columns: `role`, `user_pass`, `display_name`, `first_name`, `last_name`, etc.

```bash
# Import from local file
wp user import-csv users.csv

# Import from URL
wp user import-csv https://example.com/users.csv

# Import and send welcome emails
wp user import-csv users.csv --send-email

# Import only new users, skip existing
wp user import-csv users.csv --skip-update
```

Example CSV:

```csv
user_login,user_email,role,first_name,last_name,display_name
johndoe,john@example.com,author,John,Doe,John Doe
janesmith,jane@example.com,editor,Jane,Smith,Jane Smith
```

### wp user set-role

Sets the user's role. Replaces any existing roles.

```
wp user set-role <user> [<role>]
```

| Option | Description |
|--------|-------------|
| `<user>` | User ID, login, or email |
| `<role>` | Role to set. Omit to remove all roles |

```bash
# Set user to editor
wp user set-role 42 editor

# Set by login
wp user set-role johndoe administrator

# Remove all roles (makes user have no role)
wp user set-role 42
```

### wp user add-role

Adds a role to a user. The user retains existing roles.

```
wp user add-role <user> <role>
```

```bash
# Add editor role (user keeps existing roles too)
wp user add-role 42 editor

# Give a user both author and editor roles
wp user add-role johndoe author
wp user add-role johndoe editor
```

### wp user remove-role

Removes a role from a user.

```
wp user remove-role <user> [<role>]
```

| Option | Description |
|--------|-------------|
| `<user>` | User ID, login, or email |
| `<role>` | Role to remove. Omit to remove all roles |

```bash
# Remove editor role
wp user remove-role 42 editor

# Remove all roles from user
wp user remove-role 42
```

### wp user add-cap

Adds a capability to a user directly.

```
wp user add-cap <user> <cap>
```

```bash
# Grant a specific capability
wp user add-cap 42 edit_others_posts

# Give a subscriber the ability to upload files
wp user add-cap johndoe upload_files
```

### wp user remove-cap

Removes a capability from a user.

```
wp user remove-cap <user> <cap>
```

```bash
# Remove a specific capability
wp user remove-cap 42 edit_others_posts
```

### wp user list-caps

Lists all capabilities for a user.

```
wp user list-caps <user> [--format=<format>] [--origin=<origin>]
```

| Option | Description |
|--------|-------------|
| `<user>` | User ID, login, or email |
| `--format=<format>` | Output format: list, table, csv, json, yaml, count |
| `--origin=<origin>` | Filter: all, default (from role), custom (user-specific) |

```bash
# List all capabilities
wp user list-caps admin

# List only custom (directly assigned) capabilities
wp user list-caps 42 --origin=custom

# List default (role-inherited) capabilities
wp user list-caps 42 --origin=default

# JSON format
wp user list-caps admin --format=json

# Count capabilities
wp user list-caps admin --format=count
```

### wp user check-password

Checks if a password is valid for a user.

```
wp user check-password <user> <user_pass>
```

Returns exit code 0 if the password matches, 1 if not.

```bash
# Verify a user's password
wp user check-password admin "MyPassword123" && echo "Correct" || echo "Wrong"

# Check by user login
wp user check-password johndoe "TestPass456"
```

### wp user reset-password

Sends a password reset email or displays the new password.

```
wp user reset-password <user>... [--skip-email] [--show-password] [--porcelain]
```

| Option | Description |
|--------|-------------|
| `<user>...` | User ID, login, or email. Accepts multiple values |
| `--skip-email` | Do not send the password reset email |
| `--show-password` | Show the new password in the output |
| `--porcelain` | Output only the new password |

```bash
# Reset password and send email
wp user reset-password admin

# Reset and display the new password without emailing
wp user reset-password admin --skip-email --show-password

# Reset for multiple users
wp user reset-password admin editor1 editor2

# Get just the new password for scripting
NEW_PASS=$(wp user reset-password admin --skip-email --porcelain)
echo "New password: $NEW_PASS"
```

### wp user session

Manages user login sessions.

#### wp user session list

Lists all active sessions for a user.

```
wp user session list <user> [--fields=<fields>] [--format=<format>]
```

| Option | Description |
|--------|-------------|
| `<user>` | User ID, login, or email |
| `--fields=<fields>` | Fields to display |
| `--format=<format>` | Output format: table, csv, json, yaml |

```bash
# List sessions for a user
wp user session list admin

# JSON output
wp user session list admin --format=json
```

#### wp user session destroy

Destroys user sessions (logs them out).

```
wp user session destroy <user> [<token>] [--all]
```

| Option | Description |
|--------|-------------|
| `<user>` | User ID, login, or email |
| `<token>` | Specific session token to destroy |
| `--all` | Destroy all sessions for the user |

```bash
# Destroy all sessions for a user (force logout everywhere)
wp user session destroy admin --all

# Destroy a specific session
wp user session destroy admin abc123token

# Force logout all administrators
wp user list --role=administrator --format=ids | xargs -I {} wp user session destroy {} --all
```

### wp user application-password

Manages application passwords for REST API and XML-RPC authentication.

#### wp user application-password create

Creates a new application password for a user.

```
wp user application-password create <user> <app-name> [--app-id=<app-id>] [--porcelain]
```

| Option | Description |
|--------|-------------|
| `<user>` | User ID, login, or email |
| `<app-name>` | Human-readable name for the application |
| `--app-id=<app-id>` | Unique application identifier (UUID) |
| `--porcelain` | Output only the generated password |

```bash
# Create an application password
wp user application-password create admin "My REST Client"

# Create with a specific app ID
wp user application-password create admin "CI/CD Pipeline" --app-id=550e8400-e29b-41d4-a716-446655440000

# Capture just the password for scripting
APP_PASS=$(wp user application-password create admin "Script Access" --porcelain)
echo "Application password: $APP_PASS"
```

#### wp user application-password list

Lists application passwords for a user.

```
wp user application-password list <user> [--fields=<fields>] [--format=<format>]
    [--orderby=<field>] [--order=<asc|desc>]
```

| Option | Description |
|--------|-------------|
| `<user>` | User ID, login, or email |
| `--fields=<fields>` | Fields: uuid, app_id, name, password, created, last_used, last_ip |
| `--format=<format>` | Output format: table, csv, json, yaml |
| `--orderby=<field>` | Field to sort by |
| `--order=<order>` | Sort direction: asc, desc |

```bash
# List all application passwords for admin
wp user application-password list admin

# Show specific fields
wp user application-password list admin --fields=uuid,name,created,last_used

# JSON output
wp user application-password list admin --format=json
```

#### wp user application-password delete

Deletes one or more application passwords.

```
wp user application-password delete <user> [<uuid>...] [--all]
```

| Option | Description |
|--------|-------------|
| `<user>` | User ID, login, or email |
| `<uuid>...` | One or more UUIDs of application passwords to delete |
| `--all` | Delete all application passwords for the user |

```bash
# Delete a specific application password by UUID
wp user application-password delete admin 550e8400-e29b-41d4-a716-446655440000

# Delete all application passwords for a user
wp user application-password delete admin --all
```

#### wp user application-password get

Gets a specific application password.

```
wp user application-password get <user> <uuid> [--field=<field>] [--fields=<fields>]
    [--format=<format>]
```

```bash
# Get details of a specific application password
wp user application-password get admin 550e8400-e29b-41d4-a716-446655440000

# Get a single field
wp user application-password get admin 550e8400-e29b-41d4-a716-446655440000 --field=name
```

#### wp user application-password exists

Checks if an application password exists.

```
wp user application-password exists <user> <uuid>
```

Returns exit code 0 if it exists, 1 if not.

```bash
# Check if an application password exists
wp user application-password exists admin 550e8400-e29b-41d4-a716-446655440000
```

#### wp user application-password update

Updates an application password.

```
wp user application-password update <user> <uuid> [--<field>=<value>]
```

```bash
# Update the name of an application password
wp user application-password update admin 550e8400-e29b-41d4-a716-446655440000 --name="Renamed App"
```

#### wp user application-password record-usage

Records usage of an application password (updates last_used and last_ip).

```
wp user application-password record-usage <user> <uuid>
```

```bash
# Record usage
wp user application-password record-usage admin 550e8400-e29b-41d4-a716-446655440000
```

### wp user meta

Manages user metadata. Standard meta operations (same interface as post meta, comment meta, etc.).

#### wp user meta add

```
wp user meta add <user> <key> <value> [--format=<format>]
```

#### wp user meta get

```
wp user meta get <user> <key> [--format=<format>]
```

#### wp user meta update

```
wp user meta update <user> <key> <value> [--format=<format>]
```

#### wp user meta delete

```
wp user meta delete <user> <key> [<value>]
```

#### wp user meta list

```
wp user meta list <user> [--keys=<keys>] [--fields=<fields>] [--format=<format>]
    [--orderby=<fields>] [--order=<order>] [--unserialize]
```

#### wp user meta patch

```
wp user meta patch <action> <user> <key> <key-path>... [<value>] [--format=<format>]
```

#### wp user meta pluck

```
wp user meta pluck <user> <key> <key-path>... [--format=<format>]
```

```bash
# Add custom user meta
wp user meta add 42 custom_field "custom_value"

# Get user meta value
wp user meta get 42 custom_field

# Update user meta
wp user meta update 42 custom_field "new_value"

# Delete user meta
wp user meta delete 42 custom_field

# List all user meta
wp user meta list 42

# List specific meta keys
wp user meta list 42 --keys=first_name,last_name,description

# Get serialized meta in JSON format
wp user meta get 42 wp_capabilities --format=json

# Patch a specific key within serialized data
wp user meta patch update 42 session_tokens abc123 expiration 9999999999

# Pluck a value from serialized meta
wp user meta pluck 42 wp_capabilities administrator
```

### wp user signup

Manages multisite user signup registrations.

#### wp user signup activate

Activates a user signup.

```
wp user signup activate <id>...
```

#### wp user signup delete

Deletes a user signup.

```
wp user signup delete <id>...
```

#### wp user signup get

Gets details about a user signup.

```
wp user signup get <id> [--field=<field>] [--fields=<fields>] [--format=<format>]
```

```bash
wp user signup get 5
wp user signup get 5 --format=json
wp user signup get 5 --field=user_email
```

#### wp user signup list

Lists user signups.

```
wp user signup list [--field=<field>] [--fields=<fields>] [--format=<format>]
    [--per_page=<count>] [--paged=<page>] [--orderby=<field>] [--order=<order>]
```

```bash
# List pending signups (multisite)
wp user signup list

# Activate a signup
wp user signup activate 5

# Delete a signup
wp user signup delete 5
```

### wp user spam

Marks a user as a spammer on multisite.

```
wp user spam <user>...
```

```bash
# Mark user as spam (multisite)
wp user spam 42

# Mark multiple users as spam
wp user spam 42 43 44
```

### wp user unspam

Removes a user's spam status on multisite.

```
wp user unspam <user>...
```

```bash
# Remove spam status (multisite)
wp user unspam 42
```

### wp user term

Manages user taxonomy terms.

#### wp user term add

```
wp user term add <user> <taxonomy> <term>... [--by=<field>]
```

#### wp user term list

```
wp user term list <user> <taxonomy> [--field=<field>] [--fields=<fields>] [--format=<format>]
```

#### wp user term remove

```
wp user term remove <user> <taxonomy> <term>... [--by=<field>]
```

#### wp user term set

```
wp user term set <user> <taxonomy> <term>... [--by=<field>]
```

```bash
# List terms for a user
wp user term list 42 user_group

# Add a term to a user
wp user term add 42 user_group "premium-members"

# Set terms (replaces existing)
wp user term set 42 user_group "vip" "premium"

# Remove a term from a user
wp user term remove 42 user_group "premium-members"
```

## wp role

Manages user roles in WordPress.

### wp role create

Creates a new role.

```
wp role create <role-key> <role-name> [--clone=<role>]
```

| Option | Description |
|--------|-------------|
| `<role-key>` | Internal role identifier (slug) |
| `<role-name>` | Human-readable role display name |
| `--clone=<role>` | Clone capabilities from an existing role |

```bash
# Create a role with no capabilities
wp role create moderator "Forum Moderator"

# Create a role by cloning another role's capabilities
wp role create senior_editor "Senior Editor" --clone=editor

# Create a custom role cloned from author
wp role create freelancer "Freelance Writer" --clone=author
```

### wp role delete

Deletes a role.

```
wp role delete <role-key>
```

```bash
# Delete a custom role
wp role delete moderator

# Delete role and reassign users first
wp user list --role=moderator --format=ids | xargs -I {} wp user set-role {} subscriber
wp role delete moderator
```

### wp role exists

Checks if a role exists.

```
wp role exists <role-key>
```

Returns exit code 0 if the role exists, 1 if not.

```bash
# Check if a role exists
wp role exists editor && echo "Role exists" || echo "Role not found"

# Conditional role creation
wp role exists moderator || wp role create moderator "Forum Moderator" --clone=editor
```

### wp role list

Lists all roles.

```
wp role list [--fields=<fields>] [--field=<field>] [--format=<format>]
```

| Option | Description |
|--------|-------------|
| `--fields=<fields>` | Fields to display: name, role |
| `--field=<field>` | Output a single field |
| `--format=<format>` | Output format: table, csv, json, yaml, count |

```bash
# List all roles
wp role list

# List roles in JSON format
wp role list --format=json

# Get just role slugs
wp role list --field=role

# Count roles
wp role list --format=count
```

### wp role reset

Resets roles to WordPress defaults.

```
wp role reset [<role-key>...] [--all]
```

| Option | Description |
|--------|-------------|
| `<role-key>...` | One or more roles to reset |
| `--all` | Reset all default roles |

```bash
# Reset a specific role to defaults
wp role reset editor

# Reset all default roles
wp role reset --all

# Reset multiple specific roles
wp role reset editor author contributor
```

## wp cap

Manages capabilities for a role.

### wp cap add

Adds capabilities to a role.

```
wp cap add <role> <cap>... [--grant]
```

| Option | Description |
|--------|-------------|
| `<role>` | Role key to add capabilities to |
| `<cap>...` | One or more capabilities to add |
| `--grant` | Grant the capability (true). Use --no-grant to explicitly deny |

```bash
# Add a single capability to a role
wp cap add author manage_categories

# Add multiple capabilities
wp cap add editor manage_options edit_theme_options

# Add a custom capability
wp cap add moderator moderate_comments delete_others_posts ban_users

# Explicitly deny a capability (grant=false)
wp cap add contributor upload_files --no-grant
```

### wp cap remove

Removes capabilities from a role.

```
wp cap remove <role> <cap>...
```

| Option | Description |
|--------|-------------|
| `<role>` | Role key to remove capabilities from |
| `<cap>...` | One or more capabilities to remove |

```bash
# Remove a capability from a role
wp cap remove editor manage_options

# Remove multiple capabilities
wp cap remove author delete_published_posts edit_published_posts

# Remove a custom capability
wp cap remove moderator ban_users
```

### wp cap list

Lists capabilities for a role.

```
wp cap list <role> [--format=<format>] [--show-grant]
```

| Option | Description |
|--------|-------------|
| `<role>` | Role key to list capabilities for |
| `--format=<format>` | Output format: list, table, csv, json, yaml, count |
| `--show-grant` | Show whether capability is granted (true/false) |

```bash
# List all capabilities for a role
wp cap list editor

# Show grant status
wp cap list editor --show-grant

# JSON format
wp cap list administrator --format=json

# Count capabilities for a role
wp cap list editor --format=count

# Compare two roles
diff <(wp cap list editor --format=json) <(wp cap list author --format=json)
```

## wp super-admin

Manages super admin users on multisite installations.

### wp super-admin add

Grants super admin privileges to a user.

```
wp super-admin add <user>...
```

```bash
# Grant super admin to a user
wp super-admin add admin

# Grant to multiple users
wp super-admin add admin johndoe janesmith

# Grant by user ID
wp super-admin add 1 2 3
```

### wp super-admin remove

Revokes super admin privileges from a user.

```
wp super-admin remove <user>...
```

```bash
# Revoke super admin from a user
wp super-admin remove johndoe

# Revoke from multiple users
wp super-admin remove johndoe janesmith
```

### wp super-admin list

Lists all super admin users.

```
wp super-admin list
```

```bash
# List all super admins
wp super-admin list
```

## Common Workflows

### User Audit and Cleanup

```bash
# Full user audit: list all users with roles
wp user list --fields=ID,user_login,user_email,user_registered,roles --format=csv > user-audit.csv

# Find administrators
wp user list --role=administrator --fields=ID,user_login,user_email

# Find users with no role
wp user list --fields=ID,user_login,roles | grep -E "\s+$"

# Count users by role
echo "Administrators: $(wp user list --role=administrator --format=count)"
echo "Editors: $(wp user list --role=editor --format=count)"
echo "Authors: $(wp user list --role=author --format=count)"
echo "Contributors: $(wp user list --role=contributor --format=count)"
echo "Subscribers: $(wp user list --role=subscriber --format=count)"
echo "Total: $(wp user list --format=count)"
```

### Bulk User Management

```bash
# Create users from a CSV
wp user import-csv users.csv --send-email

# Generate test users for development
wp user generate --count=50 --role=subscriber

# Change all authors to contributors
wp user list --role=author --format=ids | xargs -I {} wp user set-role {} contributor

# Delete all subscribers and reassign their content
wp user list --role=subscriber --format=ids | xargs wp user delete --reassign=1 --yes

# Reset passwords for all editors
wp user list --role=editor --format=ids | xargs wp user reset-password --skip-email --show-password
```

### Security Operations

```bash
# Force logout all users
wp user list --format=ids | xargs -I {} wp user session destroy {} --all

# Force logout all administrators
wp user list --role=administrator --format=ids | xargs -I {} wp user session destroy {} --all

# Audit application passwords
wp user list --role=administrator --format=ids | while read uid; do
  echo "=== User $uid ==="
  wp user application-password list "$uid" --fields=uuid,name,last_used,last_ip 2>/dev/null
done

# Remove all application passwords for a compromised user
wp user application-password delete compromised_user --all

# Reset compromised admin password and force logout
wp user update admin --user_pass="$(openssl rand -base64 24)"
wp user session destroy admin --all

# Check if a user has a specific capability
wp user list-caps admin | grep manage_options && echo "Has manage_options"
```

### Custom Roles Setup

```bash
# Create a content manager role based on editor
wp role create content_manager "Content Manager" --clone=editor

# Add extra capabilities
wp cap add content_manager manage_categories edit_theme_options

# Create a read-only analyst role
wp role create analyst "Analyst" --clone=subscriber
wp cap add analyst read_private_posts read_private_pages

# Create a moderator role
wp role create moderator "Moderator" --clone=contributor
wp cap add moderator moderate_comments edit_others_posts delete_others_posts

# Verify the role setup
wp cap list content_manager --show-grant
wp cap list analyst --show-grant
wp cap list moderator --show-grant

# Clean up: remove a custom role and reassign users
wp user list --role=content_manager --format=ids | xargs -I {} wp user set-role {} editor
wp role delete content_manager
```

### Multisite User Operations

```bash
# List super admins
wp super-admin list

# Grant super admin privileges
wp super-admin add johndoe

# Mark user as spam across the network
wp user spam 42

# Remove spam status
wp user unspam 42

# Delete user from entire network
wp user delete 42 --network --reassign=1 --yes

# List pending signups
wp user signup list

# Activate a pending signup
wp user signup activate 5
```

### User Meta Operations

```bash
# Store custom data on a user
wp user meta add 42 company "Acme Corp"
wp user meta add 42 department "Engineering"

# Read user meta
wp user meta get 42 company

# List all meta for a user
wp user meta list 42 --format=table

# Update user meta
wp user meta update 42 company "New Corp"

# Delete user meta
wp user meta delete 42 company

# Bulk export user meta
wp user list --format=ids | while read uid; do
  echo "User $uid: $(wp user meta get $uid company 2>/dev/null)"
done
```
