Confession-Booth 💬

Version: 1.0.0
Summary: Anonymous confession booth built on the Stacks blockchain

🧩 Description

The Confession-Booth contract allows users to post anonymous confessions that are immutably stored and timestamped on the Stacks blockchain.
Each confession includes its text, category, timestamp, and appreciation count.
Other users can appreciate (like) a confession, but only once per confession.

This smart contract demonstrates how to manage anonymous user-generated content with on-chain persistence and transparent appreciation tracking.

⚙️ Features

✍️ Submit Confessions: Users can post confessions with content and category.

❤️ Appreciate Confessions: Users can show appreciation once per confession.

🕒 Timestamped Records: Each confession stores both timestamp and block height.

🔍 Query Options:

Get individual confessions

Get total confessions

View most recent confessions

Filter by category

Filter by block range

Retrieve most appreciated confessions

📜 Data Structures
Constants
Constant	Description
ERR-INVALID-CONFESSION	Thrown when the confession text is empty.
ERR-CONFESSION-TOO-LONG	Thrown when confession exceeds 1000 characters.
ERR-INVALID-CATEGORY	Thrown when the category is invalid or empty.
ERR-CONFESSION-NOT-FOUND	Thrown when the confession ID does not exist.
ERR-ALREADY-APPRECIATED	Thrown when a user tries to appreciate the same confession twice.
MAX-CONFESSION-LENGTH	Maximum allowed confession length (1000 chars).
Data Variables
Variable	Type	Purpose
confession-counter	uint	Tracks the total number of confessions submitted.
recent-confessions	(list 10 uint)	Stores the IDs of the 10 most recent confessions.
Data Maps
Map	Key	Value	Purpose
confessions	{ confession-id: uint }	{ content, category, timestamp, block-height, appreciation-count }	Stores all confession details.
appreciations	{ confession-id, appreciator }	{ appreciated: bool }	Tracks who has appreciated each confession.
🚀 Public Functions
submit-confession (content (string-ascii 1000)) (category (string-ascii 20))

Posts a new confession.
Validates content length and category, stores it, and updates the recent list.
Returns: ok confession-id

appreciate-confession (confession-id uint)

Lets a user appreciate a confession (only once per confession).
Increments appreciation count for that confession.
Returns: ok true

🔍 Read-Only Functions
Function	Purpose
get-confession (confession-id)	Retrieves a specific confession’s data.
get-total-confessions	Returns the total number of confessions.
get-recent-confessions	Lists the most recent confessions (max 10).
get-confessions-by-category (category)	Filters recent confessions by category.
get-confessions-in-block-range (start-block, end-block)	Filters confessions by block height range.
get-most-appreciated-confessions	Returns recent confessions (can be expanded to ranking).
🧠 Private Helper Functions

get-confession-id-tuple – Returns a record containing a confession ID.

confession-in-range-helper – Checks if a confession was created within a block range.

confession-matches-category – Helper for category filtering.

confession-in-block-range – Validates confession timestamps.

confession-appreciation-compare – Compares two confessions by appreciation count.

🧪 Example Usage
Submit a Confession
(contract-call? .confession-booth submit-confession "I skipped class today" "school")

Appreciate a Confession
(contract-call? .confession-booth appreciate-confession u1)

Get Confession Details
(contract-call? .confession-booth get-confession u1)

Get Total Confessions
(contract-call? .confession-booth get-total-confessions)

🔐 Error Handling

Each asserts! ensures invalid submissions or duplicate appreciations fail gracefully, maintaining data integrity.

🧰 Future Improvements

Pagination for older confessions

Ranking for “most appreciated”

Optional moderation categories

Encrypted off-chain message storage for longer texts

📄 License

MIT License