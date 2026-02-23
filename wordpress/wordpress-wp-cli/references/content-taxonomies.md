# Content & Taxonomies WP-CLI Reference

Complete reference for WP-CLI commands covering posts, comments, terms, taxonomies, post types, media, menus, widgets, sidebars, embeds, and import/export operations.

---

## wp post

Manages posts, custom post types, and their metadata and taxonomy terms.

### wp post create

Creates a new post.

```
wp post create [<file>] [--post_author=<post_author>] [--post_date=<post_date>]
    [--post_date_gmt=<post_date_gmt>] [--post_content=<post_content>]
    [--post_content_filtered=<post_content_filtered>] [--post_title=<post_title>]
    [--post_excerpt=<post_excerpt>] [--post_status=<post_status>]
    [--post_type=<post_type>] [--comment_status=<comment_status>]
    [--ping_status=<ping_status>] [--post_password=<post_password>]
    [--post_name=<post_name>] [--to_ping=<to_ping>] [--pinged=<pinged>]
    [--post_modified=<post_modified>] [--post_modified_gmt=<post_modified_gmt>]
    [--post_parent=<post_parent>] [--menu_order=<menu_order>]
    [--post_mime_type=<post_mime_type>] [--guid=<guid>]
    [--post_category=<post_category>] [--tags_input=<tags_input>]
    [--tax_input=<tax_input>] [--meta_input=<meta_input>]
    [--<field>=<value>] [--edit] [--porcelain]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `<file>` | Read post content from file. Use `-` for STDIN |
| `--post_status` | `draft`, `pending`, `private`, `publish` |
| `--post_type` | Post type slug (default: `post`) |
| `--post_category` | Comma-separated list of category IDs |
| `--tags_input` | Comma-separated list of tags |
| `--tax_input` | JSON object of taxonomy terms |
| `--meta_input` | JSON object of meta key-value pairs |
| `--edit` | Launch system editor to write content |
| `--porcelain` | Output only the new post ID |

**Examples:**

```bash
# Create a simple published post
wp post create --post_type=post --post_title="Hello World" \
  --post_content="Welcome to my site." --post_status=publish

# Create post with categories and tags
wp post create --post_type=post --post_title="Product Review" \
  --post_status=publish --post_category=3,5 --tags_input="review,featured"

# Create post with custom taxonomy terms
wp post create --post_title="Portfolio Item" --post_type=portfolio \
  --tax_input='{"portfolio_category":["web-design","branding"]}'

# Create post with meta fields
wp post create --post_title="Event" --post_type=event \
  --meta_input='{"event_date":"2025-06-15","event_location":"New York"}'

# Create post from a file
wp post create ./content.txt --post_title="From File" --post_status=draft

# Create post from STDIN
echo "Post content here" | wp post create --post_title="From STDIN" --post_status=draft -

# Create post and capture ID
POST_ID=$(wp post create --post_title="New Post" --post_status=draft --porcelain)
echo "Created post $POST_ID"

# Create a page with parent
wp post create --post_type=page --post_title="Child Page" \
  --post_parent=42 --menu_order=5 --post_status=publish

# Create post with specific author and date
wp post create --post_title="Backdated Post" --post_author=3 \
  --post_date="2024-01-15 10:30:00" --post_status=publish
```

### wp post list

Lists posts.

```
wp post list [--field=<field>] [--fields=<fields>] [--format=<format>]
    [--post_type=<post_type>] [--post_status=<post_status>]
    [--post__in=<post__in>] [--post__not_in=<post__not_in>]
    [--post_parent=<post_parent>] [--author=<author>]
    [--author__in=<author__in>] [--author__not_in=<author__not_in>]
    [--orderby=<orderby>] [--order=<order>]
    [--meta_key=<meta_key>] [--meta_value=<meta_value>]
    [--s=<search>] [--category__in=<category__in>] [--tag__in=<tag__in>]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `--fields` | Limit output columns. Default: `ID,post_title,post_name,post_date,post_status` |
| `--format` | `table`, `csv`, `json`, `yaml`, `ids`, `count` |
| `--post_type` | Filter by post type (default: `post`) |
| `--post_status` | Filter by status: `publish`, `draft`, `pending`, `private`, `trash`, `any` |
| `--s` | Search keyword in title and content |
| `--orderby` | Sort field: `ID`, `date`, `title`, `modified`, `rand`, `menu_order`, `meta_value` |
| `--order` | Sort direction: `ASC`, `DESC` |

**Examples:**

```bash
# List all published posts
wp post list --post_status=publish

# List pages with specific fields
wp post list --post_type=page --fields=ID,post_title,post_parent,menu_order

# Search posts by keyword
wp post list --s="product launch" --post_status=any

# List posts by author
wp post list --author=3 --post_status=publish

# List posts in specific categories
wp post list --category__in=5,12 --post_status=publish

# List posts with specific tag
wp post list --tag__in=7 --fields=ID,post_title

# Get post count by type
wp post list --post_type=product --format=count

# List post IDs for piping
wp post list --post_type=post --post_status=draft --format=ids

# List posts with meta filtering
wp post list --meta_key=featured --meta_value=yes --post_type=post

# Export posts as JSON
wp post list --post_type=post --post_status=publish --format=json > posts.json

# List child pages of a specific parent
wp post list --post_type=page --post_parent=10 --orderby=menu_order --order=ASC

# List custom post type entries sorted by date
wp post list --post_type=event --orderby=date --order=DESC --fields=ID,post_title,post_date
```

### wp post delete

Deletes an existing post.

```
wp post delete <id>... [--force] [--defer-term-counting]
```

**Options:**

| Option | Description |
|--------|-------------|
| `<id>...` | One or more post IDs |
| `--force` | Skip trash and permanently delete |
| `--defer-term-counting` | Recalculate term counts after all deletions |

**Examples:**

```bash
# Move post to trash
wp post delete 42

# Permanently delete post
wp post delete 42 --force

# Delete multiple posts
wp post delete 42 55 78 --force

# Delete all draft posts
wp post list --post_status=draft --format=ids | xargs wp post delete --force

# Delete all posts in trash
wp post list --post_status=trash --format=ids | xargs wp post delete --force

# Delete all posts of a custom type
wp post list --post_type=temp_data --format=ids | xargs wp post delete --force --defer-term-counting

# Delete posts older than a year
wp post list --post_type=post --fields=ID --format=ids \
  --date_query='[{"before":"1 year ago"}]' | xargs wp post delete --force
```

### wp post update

Updates one or more existing posts.

```
wp post update <id>... [<file>] [--post_title=<title>] [--post_content=<content>]
    [--post_status=<status>] [--<field>=<value>] [--defer-term-counting]
```

Accepts the same field options as `wp post create`.

**Examples:**

```bash
# Update post title
wp post update 42 --post_title="Updated Title"

# Change post status to published
wp post update 42 --post_status=publish

# Update content from file
wp post update 42 ./updated-content.html

# Bulk update post author
wp post list --author=5 --format=ids | xargs wp post update --post_author=3

# Change all posts of a type to draft
wp post list --post_type=event --post_status=publish --format=ids | \
  xargs wp post update --post_status=draft
```

### wp post get

Gets details about a post.

```
wp post get <id> [--field=<field>] [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# Get full post details
wp post get 42

# Get specific field value
wp post get 42 --field=post_title

# Get post as JSON
wp post get 42 --format=json

# Get only selected fields
wp post get 42 --fields=ID,post_title,post_status,post_date
```

### wp post exists

Verifies whether a post exists.

```
wp post exists <id>
```

Returns exit code 0 if the post exists, 1 if it does not.

**Examples:**

```bash
# Check if post exists
wp post exists 42 && echo "Post exists" || echo "Post not found"

# Use in conditional scripts
if wp post exists 42; then
  wp post update 42 --post_status=publish
fi
```

### wp post generate

Generates posts for testing or development.

```
wp post generate [--count=<number>] [--post_type=<type>] [--post_status=<status>]
    [--post_title=<post_title>] [--post_author=<post_author>]
    [--post_date=<post_date>] [--post_content] [--max_depth=<number>]
    [--format=<format>]
```

**Examples:**

```bash
# Generate 50 test posts
wp post generate --count=50

# Generate pages with hierarchy
wp post generate --count=20 --post_type=page --max_depth=3

# Generate posts with specific author
wp post generate --count=10 --post_author=2 --post_status=publish

# Generate custom post type entries
wp post generate --count=25 --post_type=product --post_status=publish
```

### wp post edit

Launches the system editor to edit post content.

```
wp post edit <id>
```

**Examples:**

```bash
# Open post in default editor
wp post edit 42

# Use specific editor
EDITOR=nano wp post edit 42
```

### wp post url-to-id

Gets the post ID for a given URL.

```
wp post url-to-id <url>
```

**Examples:**

```bash
# Get post ID from URL
wp post url-to-id "https://example.com/hello-world/"

# Use in scripts
POST_ID=$(wp post url-to-id "https://example.com/about/")
wp post get "$POST_ID" --field=post_status
```

### wp post meta

Manages post custom fields (metadata).

**Subcommands:** `add`, `delete`, `get`, `list`, `patch`, `pluck`, `update`

```bash
# Add meta field
wp post meta add 42 color "blue"

# Get meta value
wp post meta get 42 color

# Update meta value (creates if not exists)
wp post meta update 42 color "red"

# Delete meta field
wp post meta delete 42 color

# List all meta for a post
wp post meta list 42

# List meta as JSON
wp post meta list 42 --format=json

# Patch a specific key in a serialized meta value
wp post meta patch update 42 settings key "new_value"

# Pluck a value from serialized meta
wp post meta pluck 42 settings key

# Add multiple meta values for the same key
wp post meta add 42 related_ids 10
wp post meta add 42 related_ids 20
wp post meta add 42 related_ids 30

# Clean duplicate post meta entries (removes identical key+value pairs)
wp post meta clean-duplicates
```

### wp post term

Manages taxonomy terms assigned to a post.

**Subcommands:** `add`, `list`, `remove`, `set`

```bash
# List terms assigned to a post
wp post term list 42 category
wp post term list 42 post_tag --format=ids

# Add terms to a post (appends)
wp post term add 42 category 5 12

# Set terms on a post (replaces existing)
wp post term set 42 category 5 12

# Remove terms from a post
wp post term remove 42 category 5

# Add terms by slug
wp post term add 42 post_tag --by=slug "featured" "popular"
```

---

## wp comment

Manages comments and comment metadata.

### wp comment create

Creates a new comment.

```
wp comment create [--comment_post_ID=<id>] [--comment_content=<content>]
    [--comment_author=<author>] [--comment_author_email=<email>]
    [--comment_author_url=<url>] [--comment_date=<date>]
    [--comment_approved=<status>] [--comment_type=<type>]
    [--comment_parent=<id>] [--user_id=<id>] [--porcelain]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `--comment_post_ID` | ID of the post to comment on |
| `--comment_content` | Comment text |
| `--comment_approved` | `0` (pending), `1` (approved), `spam`, `trash` |
| `--comment_parent` | Parent comment ID for threaded replies |
| `--user_id` | WordPress user ID of the commenter |
| `--porcelain` | Output only the new comment ID |

**Examples:**

```bash
# Create an approved comment
wp comment create --comment_post_ID=42 --comment_content="Great article!" \
  --comment_author="John" --comment_author_email="john@example.com" \
  --comment_approved=1

# Create a reply to an existing comment
wp comment create --comment_post_ID=42 --comment_content="Thanks for sharing." \
  --comment_parent=15 --user_id=3 --comment_approved=1

# Create comment and capture ID
COMMENT_ID=$(wp comment create --comment_post_ID=42 \
  --comment_content="Test comment" --porcelain)
```

### wp comment list

Lists comments.

```
wp comment list [--field=<field>] [--fields=<fields>] [--format=<format>]
    [--comment__in=<ids>] [--comment__not_in=<ids>] [--post_id=<id>]
    [--status=<status>] [--type=<type>] [--orderby=<orderby>]
    [--order=<order>] [--per_page=<number>] [--number=<number>]
    [--offset=<number>] [--author__in=<ids>] [--author__not_in=<ids>]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `--status` | `approve`, `hold`, `spam`, `trash`, `all` |
| `--post_id` | Limit to specific post |
| `--number` | Maximum comments to return |
| `--type` | Comment type filter |

**Examples:**

```bash
# List all approved comments
wp comment list --status=approve

# List comments on a specific post
wp comment list --post_id=42 --fields=comment_ID,comment_author,comment_date

# List pending comments
wp comment list --status=hold --format=table

# Count spam comments
wp comment list --status=spam --format=count

# List comments as JSON
wp comment list --status=approve --number=100 --format=json

# List comments by specific users
wp comment list --author__in=3,5 --status=approve
```

### wp comment delete

Deletes a comment.

```
wp comment delete <id>... [--force]
```

**Examples:**

```bash
# Move comment to trash
wp comment delete 15

# Permanently delete comment
wp comment delete 15 --force

# Delete all spam comments
wp comment list --status=spam --format=ids | xargs wp comment delete --force

# Delete all trashed comments
wp comment list --status=trash --format=ids | xargs wp comment delete --force
```

### wp comment update

Updates one or more comments.

```
wp comment update <id>... [--comment_content=<content>] [--comment_approved=<status>] [--<field>=<value>]
```

**Examples:**

```bash
# Update comment content
wp comment update 15 --comment_content="Updated comment text"

# Approve a comment
wp comment update 15 --comment_approved=1
```

### wp comment approve / unapprove

Approves or unapproves comments.

```
wp comment approve <id>...
wp comment unapprove <id>...
```

**Examples:**

```bash
# Approve a single comment
wp comment approve 15

# Approve multiple comments
wp comment approve 15 22 38

# Unapprove comments
wp comment unapprove 15 22
```

### wp comment spam / unspam

Marks or unmarks comments as spam.

```
wp comment spam <id>...
wp comment unspam <id>...
```

**Examples:**

```bash
# Mark as spam
wp comment spam 15

# Mark multiple as spam
wp comment spam 15 22 38

# Unmark spam
wp comment unspam 15
```

### wp comment trash / untrash

Trashes or restores comments.

```
wp comment trash <id>...
wp comment untrash <id>...
```

**Examples:**

```bash
# Trash a comment
wp comment trash 15

# Restore from trash
wp comment untrash 15
```

### wp comment count

Counts comments by status.

```
wp comment count [<post-id>]
```

**Examples:**

```bash
# Count all comments site-wide
wp comment count

# Count comments on a specific post
wp comment count 42
```

### wp comment exists

Verifies whether a comment exists.

```
wp comment exists <id>
```

**Examples:**

```bash
wp comment exists 15 && echo "Comment exists" || echo "Not found"
```

### wp comment get

Gets details about a comment.

```
wp comment get <id> [--field=<field>] [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# Get full comment details
wp comment get 15

# Get comment content only
wp comment get 15 --field=comment_content

# Get comment as JSON
wp comment get 15 --format=json
```

### wp comment status

Gets the status of a comment.

```
wp comment status <id>
```

**Examples:**

```bash
wp comment status 15
# Output: approved
```

### wp comment generate

Generates comments for testing.

```
wp comment generate [--count=<number>] [--post_id=<id>] [--format=<format>]
```

**Examples:**

```bash
# Generate 50 test comments
wp comment generate --count=50

# Generate comments on a specific post
wp comment generate --count=20 --post_id=42
```

### wp comment recount

Recalculates the comment_count for one or more posts.

```
wp comment recount <id>...
```

**Examples:**

```bash
# Recount comments on specific posts
wp comment recount 42 55

# Recount all posts
wp post list --format=ids | xargs wp comment recount
```

### wp comment meta

Manages comment metadata.

**Subcommands:** `add`, `delete`, `get`, `list`, `patch`, `pluck`, `update`

```bash
# Add meta to a comment
wp comment meta add 15 rating 5

# Get comment meta value
wp comment meta get 15 rating

# List all meta for a comment
wp comment meta list 15

# Update comment meta
wp comment meta update 15 rating 4

# Delete comment meta
wp comment meta delete 15 rating

# Patch a value in serialized comment meta
wp comment meta patch update 15 settings key "new_value"

# Pluck a value from serialized comment meta
wp comment meta pluck 15 settings key
```

---

## wp term

Manages taxonomy terms and their metadata.

### wp term create

Creates a new term.

```
wp term create <taxonomy> <term> [--slug=<slug>] [--description=<description>]
    [--parent=<term-id>] [--porcelain]
```

**Examples:**

```bash
# Create a category
wp term create category "Web Development"

# Create category with slug and description
wp term create category "Machine Learning" \
  --slug=machine-learning --description="Articles about ML and AI"

# Create child category
wp term create category "React" --parent=15

# Create a tag
wp term create post_tag "tutorial"

# Create custom taxonomy term
wp term create product_category "Electronics" --slug=electronics

# Create term and capture ID
TERM_ID=$(wp term create category "New Category" --porcelain)
echo "Created term $TERM_ID"
```

### wp term list

Lists terms in a taxonomy.

```
wp term list <taxonomy> [--field=<field>] [--fields=<fields>] [--format=<format>]
    [--orderby=<orderby>] [--order=<order>] [--hide_empty] [--include=<ids>]
    [--exclude=<ids>] [--number=<number>] [--offset=<number>]
    [--search=<search>] [--slug=<slug>] [--child_of=<id>]
    [--parent=<id>] [--term_taxonomy_id=<id>] [--url]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `--hide_empty` | Only show terms assigned to posts |
| `--orderby` | `name`, `slug`, `term_id`, `count`, `description` |
| `--child_of` | Get all descendants of a term |
| `--parent` | Get direct children only |
| `--url` | Include term archive URL in output |

**Examples:**

```bash
# List all categories
wp term list category

# List categories with post counts
wp term list category --fields=term_id,name,slug,count

# List non-empty tags
wp term list post_tag --hide_empty

# List child terms of a parent
wp term list category --parent=5

# List all descendants of a term
wp term list category --child_of=5

# Search terms
wp term list category --search="develop"

# List terms as JSON
wp term list category --format=json

# Get term IDs for piping
wp term list post_tag --format=ids

# Count terms in taxonomy
wp term list category --format=count

# List custom taxonomy terms with URLs
wp term list product_category --fields=term_id,name,slug,count --url
```

### wp term delete

Deletes a term.

```
wp term delete <taxonomy> <term-id>...
```

**Examples:**

```bash
# Delete a category
wp term delete category 15

# Delete multiple tags
wp term delete post_tag 10 12 14

# Delete all terms in a custom taxonomy
wp term list product_tag --format=ids | xargs wp term delete product_tag

# Delete empty categories
wp term list category --fields=term_id --format=ids \
  --orderby=count --order=ASC --number=0 | \
  xargs -I{} sh -c 'count=$(wp term get category {} --field=count); [ "$count" -eq 0 ] && wp term delete category {}'
```

### wp term update

Updates a term.

```
wp term update <taxonomy> <term-id> [--name=<name>] [--slug=<slug>]
    [--description=<description>] [--parent=<term-id>]
```

**Examples:**

```bash
# Rename a category
wp term update category 15 --name="Updated Name"

# Change slug
wp term update category 15 --slug="new-slug"

# Update description
wp term update category 15 --description="New description for this category"

# Move term under a different parent
wp term update category 15 --parent=20
```

### wp term get

Gets details about a term.

```
wp term get <taxonomy> <term-id> [--field=<field>] [--fields=<fields>]
    [--format=<format>] [--by=<field>]
```

**Options:**

| Option | Description |
|--------|-------------|
| `--by` | Look up by `id` (default), `slug`, or `name` |

**Examples:**

```bash
# Get term details by ID
wp term get category 15

# Get term by slug
wp term get category web-development --by=slug

# Get term by name
wp term get category "Web Development" --by=name

# Get specific field
wp term get category 15 --field=count

# Get term as JSON
wp term get category 15 --format=json
```

### wp term generate

Generates terms for testing.

```
wp term generate <taxonomy> [--count=<number>] [--max_depth=<number>] [--format=<format>]
```

**Examples:**

```bash
# Generate 50 categories
wp term generate category --count=50

# Generate hierarchical categories
wp term generate category --count=30 --max_depth=3

# Generate tags
wp term generate post_tag --count=100
```

### wp term migrate

Migrates a term from one taxonomy to another.

```
wp term migrate <term-id> [--by=<field>] [--from=<taxonomy>] [--to=<taxonomy>]
```

**Examples:**

```bash
# Migrate term from category to custom taxonomy
wp term migrate 15 --from=category --to=product_category

# Migrate by slug
wp term migrate web-dev --by=slug --from=category --to=topic
```

### wp term recount

Recalculates term counts for one or more taxonomies.

```
wp term recount <taxonomy>...
```

**Examples:**

```bash
# Recount categories
wp term recount category

# Recount multiple taxonomies
wp term recount category post_tag product_category
```

### wp term meta

Manages term metadata.

**Subcommands:** `add`, `delete`, `get`, `list`, `patch`, `pluck`, `update`

```bash
# Add term meta
wp term meta add 15 icon "folder"

# Get term meta
wp term meta get 15 icon

# List all meta for a term
wp term meta list 15

# Update term meta
wp term meta update 15 icon "tag"

# Delete term meta
wp term meta delete 15 icon

# Patch a value in serialized term meta
wp term meta patch update 15 settings key "new_value"

# Pluck a value from serialized term meta
wp term meta pluck 15 settings key
```

---

## wp taxonomy

Lists and retrieves details about registered taxonomies.

### wp taxonomy list

Lists registered taxonomies.

```
wp taxonomy list [--field=<field>] [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# List all taxonomies
wp taxonomy list

# List with specific fields
wp taxonomy list --fields=name,label,object_type,public

# List taxonomy names only
wp taxonomy list --field=name

# List taxonomies as JSON
wp taxonomy list --format=json

# List only public taxonomies
wp taxonomy list --fields=name,label,public
```

### wp taxonomy get

Gets details about a registered taxonomy.

```
wp taxonomy get <taxonomy> [--field=<field>] [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# Get category taxonomy details
wp taxonomy get category

# Get specific field
wp taxonomy get category --field=labels

# Get as JSON
wp taxonomy get post_tag --format=json

# Check if taxonomy is hierarchical
wp taxonomy get category --field=hierarchical
```

---

## wp post-type

Lists and retrieves details about registered post types.

### wp post-type list

Lists registered post types.

```
wp post-type list [--field=<field>] [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# List all post types
wp post-type list

# List with specific fields
wp post-type list --fields=name,label,public,hierarchical

# List post type names only
wp post-type list --field=name

# List as JSON
wp post-type list --format=json
```

### wp post-type get

Gets details about a registered post type.

```
wp post-type get <post-type> [--field=<field>] [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# Get page post type details
wp post-type get page

# Get specific field
wp post-type get post --field=supports

# Check post type capabilities
wp post-type get product --field=cap

# Get as JSON
wp post-type get page --format=json
```

---

## wp media

Manages media attachments: importing, regenerating thumbnails, and image sizes.

### wp media import

Creates attachments from local files or URLs.

```
wp media import <file>... [--post_id=<post_id>] [--title=<title>]
    [--caption=<caption>] [--alt=<alt_text>] [--desc=<description>]
    [--featured_image] [--porcelain] [--preserve-filetime] [--skip-copy]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `<file>...` | Path to file(s) or URL(s) to import |
| `--post_id` | Attach to specific post |
| `--title` | Attachment title |
| `--caption` | Attachment caption |
| `--alt` | Alt text for images |
| `--desc` | Attachment description |
| `--featured_image` | Set as featured image of `--post_id` |
| `--porcelain` | Output only attachment IDs |
| `--preserve-filetime` | Keep original file modification time |
| `--skip-copy` | Do not copy the file, use it in place (local only) |

**Examples:**

```bash
# Import a local image
wp media import /path/to/image.jpg --title="Hero Image"

# Import from URL
wp media import https://example.com/photo.jpg --title="Downloaded Photo"

# Import and set as featured image
wp media import /path/to/featured.jpg --post_id=42 --featured_image

# Import with alt text and caption
wp media import /path/to/product.jpg --post_id=42 \
  --title="Product Photo" --alt="Red widget" --caption="Our best-selling widget"

# Bulk import all images from a directory
wp media import /path/to/images/*.jpg

# Import and capture attachment ID
ATTACHMENT_ID=$(wp media import /path/to/logo.png --porcelain)

# Import from URL with metadata
wp media import https://example.com/banner.png --title="Banner" \
  --alt="Site banner" --desc="Homepage banner image"
```

### wp media regenerate

Regenerates thumbnails for existing attachments.

```
wp media regenerate [<attachment-id>...] [--image_size=<image_size>]
    [--skip-delete] [--only-missing] [--yes]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `<attachment-id>...` | Specific attachment IDs (omit for all) |
| `--image_size` | Only regenerate specific size |
| `--skip-delete` | Do not delete old thumbnail files |
| `--only-missing` | Only generate sizes that are missing |
| `--yes` | Skip confirmation prompt |

**Examples:**

```bash
# Regenerate all thumbnails
wp media regenerate --yes

# Regenerate specific attachment
wp media regenerate 42

# Regenerate only missing sizes
wp media regenerate --only-missing --yes

# Regenerate specific image size
wp media regenerate --image_size=thumbnail --yes

# Regenerate without deleting old files
wp media regenerate --skip-delete --yes

# Regenerate for specific attachments
wp media regenerate 42 55 78
```

### wp media image-size

Lists registered image sizes.

```
wp media image-size [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# List all image sizes
wp media image-size

# List with all fields
wp media image-size --fields=name,width,height,crop

# List as JSON
wp media image-size --format=json
```

### wp media fix-orientation

Fixes image orientation based on EXIF data.

```
wp media fix-orientation [<attachment-id>...] [--dry-run]
```

**Examples:**

```bash
# Fix orientation for all images
wp media fix-orientation

# Dry run to check what would change
wp media fix-orientation --dry-run

# Fix specific attachment
wp media fix-orientation 42
```

---

## wp menu

Manages navigation menus, menu items, and menu locations.

### wp menu create

Creates a new navigation menu.

```
wp menu create <menu-name> [--porcelain]
```

**Examples:**

```bash
# Create a menu
wp menu create "Main Navigation"

# Create menu and capture ID
MENU_ID=$(wp menu create "Footer Menu" --porcelain)
echo "Created menu $MENU_ID"
```

### wp menu delete

Deletes one or more menus.

```
wp menu delete <menu>...
```

**Examples:**

```bash
# Delete a menu by name
wp menu delete "Main Navigation"

# Delete by menu ID
wp menu delete 5

# Delete multiple menus
wp menu delete 5 8 12
```

### wp menu list

Lists navigation menus.

```
wp menu list [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# List all menus
wp menu list

# List with specific fields
wp menu list --fields=term_id,name,slug,count

# List as JSON
wp menu list --format=json
```

### wp menu item

Manages items within navigation menus.

#### wp menu item add-custom

Adds a custom link to a menu.

```
wp menu item add-custom <menu> <title> <link> [--description=<description>]
    [--attr-title=<attr-title>] [--target=<target>] [--classes=<classes>]
    [--position=<position>] [--parent-id=<parent-id>] [--porcelain]
```

**Examples:**

```bash
# Add custom link
wp menu item add-custom "Main Navigation" "Google" "https://google.com"

# Add with target blank
wp menu item add-custom "Main Navigation" "External Link" "https://example.com" \
  --target=_blank --classes="external-link"

# Add as submenu item
wp menu item add-custom "Main Navigation" "Sub Item" "https://example.com/sub" \
  --parent-id=42

# Add at specific position
wp menu item add-custom "Main Navigation" "First Item" "https://example.com" \
  --position=1

# Add with description and title attribute
wp menu item add-custom "Main Navigation" "Contact Us" "/contact/" \
  --description="Get in touch" --attr-title="Contact page"
```

#### wp menu item add-post

Adds a post as a menu item.

```
wp menu item add-post <menu> <post-id> [--title=<title>] [--link=<link>]
    [--description=<description>] [--attr-title=<attr-title>]
    [--target=<target>] [--classes=<classes>] [--position=<position>]
    [--parent-id=<parent-id>] [--porcelain]
```

**Examples:**

```bash
# Add a page to the menu
wp menu item add-post "Main Navigation" 42

# Add with custom title
wp menu item add-post "Main Navigation" 42 --title="About Our Company"

# Add as submenu item at specific position
wp menu item add-post "Main Navigation" 55 --parent-id=100 --position=3
```

#### wp menu item add-term

Adds a taxonomy term as a menu item.

```
wp menu item add-term <menu> <term-id> [--taxonomy=<taxonomy>] [--title=<title>]
    [--link=<link>] [--description=<description>] [--attr-title=<attr-title>]
    [--target=<target>] [--classes=<classes>] [--position=<position>]
    [--parent-id=<parent-id>] [--porcelain]
```

**Examples:**

```bash
# Add category to menu
wp menu item add-term "Main Navigation" 5 --taxonomy=category

# Add with custom title
wp menu item add-term "Main Navigation" 5 --taxonomy=category \
  --title="All Tutorials"

# Add custom taxonomy term
wp menu item add-term "Main Navigation" 12 --taxonomy=product_category
```

#### wp menu item list

Lists menu items.

```
wp menu item list <menu> [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# List all items in a menu
wp menu item list "Main Navigation"

# List with specific fields
wp menu item list "Main Navigation" --fields=db_id,type,title,link,position

# List as JSON
wp menu item list "Main Navigation" --format=json
```

#### wp menu item delete

Deletes one or more menu items.

```
wp menu item delete <db-id>...
```

**Examples:**

```bash
# Delete a menu item
wp menu item delete 42

# Delete multiple items
wp menu item delete 42 55 78
```

#### wp menu item update

Updates a menu item.

```
wp menu item update <db-id> [--title=<title>] [--link=<link>]
    [--description=<description>] [--attr-title=<attr-title>]
    [--target=<target>] [--classes=<classes>] [--position=<position>]
    [--parent-id=<parent-id>]
```

**Examples:**

```bash
# Update menu item title
wp menu item update 42 --title="New Title"

# Move item to different position
wp menu item update 42 --position=1

# Make item a child of another
wp menu item update 42 --parent-id=30

# Update link and target
wp menu item update 42 --link="https://new-url.com" --target=_blank
```

### wp menu location

Manages theme menu locations.

#### wp menu location assign

Assigns a menu to a theme location.

```
wp menu location assign <menu> <location>
```

**Examples:**

```bash
# Assign menu to primary location
wp menu location assign "Main Navigation" primary

# Assign menu to footer location
wp menu location assign "Footer Menu" footer
```

#### wp menu location list

Lists available theme locations.

```
wp menu location list [--format=<format>]
```

**Examples:**

```bash
# List all theme locations
wp menu location list

# List as JSON
wp menu location list --format=json
```

#### wp menu location remove

Removes a menu from a location.

```
wp menu location remove <menu> <location>
```

**Examples:**

```bash
# Remove menu from location
wp menu location remove "Main Navigation" primary
```

### Complete Menu Setup Example

```bash
# Create menus
MAIN_ID=$(wp menu create "Main Navigation" --porcelain)
FOOTER_ID=$(wp menu create "Footer Links" --porcelain)

# Add pages to main menu
wp menu item add-post "$MAIN_ID" $(wp post list --post_type=page --name=home --format=ids) --title="Home"
wp menu item add-post "$MAIN_ID" $(wp post list --post_type=page --name=about --format=ids) --title="About"
wp menu item add-post "$MAIN_ID" $(wp post list --post_type=page --name=contact --format=ids) --title="Contact"

# Add custom links to footer
wp menu item add-custom "$FOOTER_ID" "Privacy Policy" "/privacy/"
wp menu item add-custom "$FOOTER_ID" "Terms of Service" "/terms/"

# Assign to theme locations
wp menu location assign "$MAIN_ID" primary
wp menu location assign "$FOOTER_ID" footer
```

---

## wp widget

Manages widgets within sidebars.

### wp widget add

Adds a widget to a sidebar.

```
wp widget add <name> <sidebar-id> [<position>] [--<field>=<value>]
```

**Arguments:**

| Argument | Description |
|----------|-------------|
| `<name>` | Widget type name (e.g., `text`, `search`, `recent-posts`) |
| `<sidebar-id>` | Sidebar ID to add widget to |
| `<position>` | Position within sidebar (1-indexed) |

**Examples:**

```bash
# Add a text widget to sidebar
wp widget add text sidebar-1 --title="Welcome" --text="Hello visitors!"

# Add search widget
wp widget add search sidebar-1

# Add recent posts widget at specific position
wp widget add recent-posts sidebar-1 2 --title="Latest Posts" --number=5

# Add categories widget
wp widget add categories sidebar-1 --title="Browse Categories" --count=1 --dropdown=0

# Add custom HTML widget
wp widget add custom_html sidebar-1 --title="Ad Banner" \
  --content='<div class="ad"><a href="/promo">Special Offer</a></div>'

# Add navigation menu widget
wp widget add nav_menu sidebar-1 --title="Quick Links" --nav_menu=5
```

### wp widget list

Lists widgets in a sidebar.

```
wp widget list <sidebar-id> [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# List widgets in a sidebar
wp widget list sidebar-1

# List with all fields
wp widget list sidebar-1 --fields=name,id,position,options

# List as JSON
wp widget list sidebar-1 --format=json

# List inactive widgets
wp widget list wp_inactive_widgets
```

### wp widget delete

Deletes one or more widgets.

```
wp widget delete <widget-id>...
```

**Examples:**

```bash
# Delete a specific widget
wp widget delete text-3

# Delete multiple widgets
wp widget delete text-3 search-2 recent-posts-4
```

### wp widget deactivate

Moves widgets to the inactive sidebar.

```
wp widget deactivate <widget-id>...
```

**Examples:**

```bash
# Deactivate a widget
wp widget deactivate text-3

# Deactivate multiple widgets
wp widget deactivate text-3 search-2
```

### wp widget move

Moves a widget to a different position or sidebar.

```
wp widget move <widget-id> [--position=<position>] [--sidebar-id=<sidebar-id>]
```

**Examples:**

```bash
# Move widget to position 1 in current sidebar
wp widget move text-3 --position=1

# Move widget to a different sidebar
wp widget move text-3 --sidebar-id=sidebar-2

# Move widget to specific position in a different sidebar
wp widget move text-3 --sidebar-id=sidebar-2 --position=3
```

### wp widget update

Updates a widget's options.

```
wp widget update <widget-id> [--<field>=<value>]
```

**Examples:**

```bash
# Update text widget content
wp widget update text-3 --title="Updated Title" --text="New content here"

# Update recent posts widget
wp widget update recent-posts-2 --number=10 --title="Recent Articles"
```

### wp widget reset

Resets a sidebar by removing all its widgets.

```
wp widget reset [<sidebar-id>...]
```

**Examples:**

```bash
# Reset a specific sidebar
wp widget reset sidebar-1

# Reset multiple sidebars
wp widget reset sidebar-1 sidebar-2
```

---

## wp sidebar

Lists registered widget areas (sidebars).

### wp sidebar list

Lists registered sidebars.

```
wp sidebar list [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# List all sidebars
wp sidebar list

# List with specific fields
wp sidebar list --fields=id,name,description

# List sidebar IDs only
wp sidebar list --field=id

# List as JSON
wp sidebar list --format=json
```

---

## wp embed

Manages oEmbed functionality for embedded content.

### wp embed cache

Manages the oEmbed cache.

**Subcommands:** `clear`, `find`, `trigger`

```bash
# Clear oEmbed cache for a post
wp embed cache clear 42

# Find cached embed for a URL in a post
wp embed cache find "https://www.youtube.com/watch?v=dQw4w9WgXcQ" 42

# Trigger caching for a post's embeds
wp embed cache trigger 42
```

### wp embed fetch

Attempts to fetch the oEmbed HTML for a given URL.

```
wp embed fetch <url> [--width=<width>] [--height=<height>] [--post-id=<id>]
    [--discover] [--skip-cache] [--raw] [--dry-run]
    [--limit-response-size=<size>]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `--width` | Maximum width for the embed |
| `--height` | Maximum height for the embed |
| `--post-id` | Cache the result for this post |
| `--discover` | Enable oEmbed discovery (default: true) |
| `--skip-cache` | Bypass the cache |
| `--raw` | Return raw oEmbed response |
| `--dry-run` | Do not save cache |

**Examples:**

```bash
# Fetch embed for a YouTube video
wp embed fetch "https://www.youtube.com/watch?v=dQw4w9WgXcQ"

# Fetch with specific dimensions
wp embed fetch "https://www.youtube.com/watch?v=dQw4w9WgXcQ" \
  --width=640 --height=360

# Fetch and cache for a post
wp embed fetch "https://twitter.com/WordPress/status/123456" --post-id=42

# Fetch without cache
wp embed fetch "https://vimeo.com/12345678" --skip-cache

# Get raw oEmbed response
wp embed fetch "https://www.youtube.com/watch?v=dQw4w9WgXcQ" --raw
```

### wp embed handler list

Lists registered embed handlers.

```
wp embed handler list [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# List all embed handlers
wp embed handler list

# List as JSON
wp embed handler list --format=json
```

### wp embed provider

Manages oEmbed providers.

#### wp embed provider list

Lists registered oEmbed providers.

```
wp embed provider list [--fields=<fields>] [--format=<format>]
```

**Examples:**

```bash
# List all providers
wp embed provider list

# List with specific fields
wp embed provider list --fields=provider,flavor,regex

# List as JSON
wp embed provider list --format=json
```

#### wp embed provider match

Gets the matching provider for a given URL.

```
wp embed provider match <url> [--discover] [--limit-response-size=<size>]
```

**Examples:**

```bash
# Find provider for a URL
wp embed provider match "https://www.youtube.com/watch?v=dQw4w9WgXcQ"

# Find provider with discovery enabled
wp embed provider match "https://example.com/embed/123" --discover
```

---

## wp export

Exports WordPress content to a WXR (WordPress eXtended RSS) file.

```
wp export [--dir=<dirname>] [--stdout] [--skip_comments] [--max_file_size=<MB>]
    [--filename_format=<format>] [--include_once=<before_posts>]
    [--allow_orphan_terms] [--start_date=<date>] [--end_date=<date>]
    [--post_type=<post-type>] [--post_type__not_in=<post-type>]
    [--post__in=<pid>] [--with_attachments] [--start_id=<pid>]
    [--max_num_posts=<num>] [--author=<author>] [--category=<name|id>]
    [--post_status=<status>]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `--dir` | Directory to save export file (default: current directory) |
| `--stdout` | Output to STDOUT instead of file |
| `--skip_comments` | Do not include comments |
| `--max_file_size` | Split into files of this size (MB) |
| `--post_type` | Export specific post type(s) (comma-separated) |
| `--post_type__not_in` | Exclude specific post type(s) |
| `--post__in` | Export specific post IDs (comma-separated) |
| `--with_attachments` | Include attachment files |
| `--start_date` | Export posts after this date (YYYY-MM-DD) |
| `--end_date` | Export posts before this date (YYYY-MM-DD) |
| `--author` | Export posts by specific author (login or ID) |
| `--category` | Export posts in specific category |
| `--post_status` | Export posts with specific status |
| `--filename_format` | Custom filename format string |

**Examples:**

```bash
# Export everything
wp export

# Export to specific directory
wp export --dir=/backups/

# Export only posts
wp export --post_type=post

# Export posts and pages
wp export --post_type=post,page

# Export without comments
wp export --skip_comments

# Export with date range
wp export --start_date=2024-01-01 --end_date=2024-12-31

# Export specific author's content
wp export --author=admin

# Export specific category
wp export --category="tutorials"

# Export specific posts
wp export --post__in=42,55,78

# Export products with attachments
wp export --post_type=product --with_attachments

# Export to STDOUT for piping
wp export --stdout > backup.xml

# Split large exports
wp export --max_file_size=50

# Export published content only
wp export --post_status=publish

# Export everything except revisions
wp export --post_type__not_in=revision

# Custom filename format
wp export --filename_format='{site}.{date}.{type}.wordpress.xml'
```

---

## wp import

Imports content from a WXR (WordPress eXtended RSS) file.

```
wp import <file>... --authors=<authors> [--skip=<data-type>]
```

**Key Options:**

| Option | Description |
|--------|-------------|
| `<file>...` | Path to one or more WXR files |
| `--authors` | **Required.** How to handle authors: `create`, `mapping.csv`, or `skip` |
| `--skip` | Skip specific data types: `attachment`, `image_resize`, `thumbnail_generation` |

**Authors Option Details:**

| Value | Behavior |
|-------|----------|
| `create` | Create new users for unknown authors |
| `skip` | Map all content to the current user |
| `mapping.csv` | CSV file mapping old logins to new ones |

**Examples:**

```bash
# Import with author creation
wp import export.xml --authors=create

# Import and skip unknown authors (map to current user)
wp import export.xml --authors=skip

# Import with author mapping file
wp import export.xml --authors=mapping.csv

# Import multiple files
wp import export-part1.xml export-part2.xml --authors=create

# Import without downloading attachments
wp import export.xml --authors=create --skip=attachment

# Import without thumbnail generation (faster)
wp import export.xml --authors=create --skip=image_resize

# Full migration import
wp import /backups/full-export.xml --authors=create
```

**Author Mapping CSV Format:**

```csv
old_login,new_login
john,john_smith
jane,jane_doe
```

---

## Common Workflows

### Content Migration Between Sites

```bash
# On source site: export all content
wp export --dir=/tmp/migration/

# Transfer files to destination server
scp /tmp/migration/*.xml user@destination:/tmp/import/

# On destination site: import
wp import /tmp/import/*.xml --authors=create

# Verify import
wp post list --post_type=post --format=count
wp post list --post_type=page --format=count
wp term list category --format=count
```

### Bulk Content Management

```bash
# Change all posts from one author to another
wp post list --author=5 --format=ids | xargs wp post update --post_author=3

# Bulk add a tag to all posts in a category
for post_id in $(wp post list --category__in=10 --format=ids); do
  wp post term add "$post_id" post_tag "featured"
done

# Remove all posts of a custom type
wp post list --post_type=obsolete_type --format=ids | xargs wp post delete --force

# Set all draft posts to pending review
wp post list --post_status=draft --format=ids | xargs wp post update --post_status=pending

# Trash all comments that are spam
wp comment list --status=spam --format=ids | xargs wp comment delete --force
```

### Media Library Maintenance

```bash
# Regenerate all thumbnails after theme change
wp media regenerate --yes

# Import images from a directory
wp media import /uploads/new-images/*.jpg

# Find unattached media
wp post list --post_type=attachment --post_parent=0 --fields=ID,post_title

# Set featured images in bulk
for post_id in $(wp post list --post_type=product --format=ids); do
  wp media import "/images/${post_id}.jpg" --post_id="$post_id" --featured_image 2>/dev/null
done
```

### Taxonomy Cleanup

```bash
# Find and delete unused categories
wp term list category --fields=term_id,name,count --orderby=count --order=ASC

# Merge terms: reassign posts from one term to another
OLD_TERM=15
NEW_TERM=20
TAXONOMY=category
for post_id in $(wp post list --category__in=$OLD_TERM --format=ids); do
  wp post term remove "$post_id" "$TAXONOMY" "$OLD_TERM"
  wp post term add "$post_id" "$TAXONOMY" "$NEW_TERM"
done
wp term delete "$TAXONOMY" "$OLD_TERM"

# Recount all taxonomy terms
wp term recount category post_tag
```

### Full Menu Rebuild

```bash
# Delete all existing menus
wp menu list --format=ids | xargs -I{} wp menu delete {}

# Create fresh menus
MAIN=$(wp menu create "Primary Menu" --porcelain)
FOOTER=$(wp menu create "Footer Menu" --porcelain)

# Add all top-level pages to main menu
for page_id in $(wp post list --post_type=page --post_parent=0 \
  --orderby=menu_order --order=ASC --format=ids); do
  wp menu item add-post "$MAIN" "$page_id"
done

# Assign to locations
wp menu location assign "$MAIN" primary
wp menu location assign "$FOOTER" footer
```
