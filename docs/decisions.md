# Decisions

1. Open Library supplies work and edition metadata in one request. Alternative rejected was a static list. Owner Adil Tusipov.
2. Search and paging run on the server. Alternative rejected was downloading and filtering the catalogue on the phone. Owner Adil Tusipov.
3. The search waits 350 ms after typing stops. Alternative rejected was a request for each keystroke. Owner Adil Tusipov.
4. Late responses use a request ID and a disposed guard. Alternative rejected was applying responses in arrival order. Owner Adil Tusipov.
5. The last good page has a timestamp and its original query. Alternative rejected was returning saved books as though they matched the new search. Owner Adil Tusipov.
6. The shelf stores a title snapshot with the Open Library work key. Alternative rejected was requiring a catalogue request to display every shelf row. Owner Adil Tusipov.
7. The shelf list uses IDs and records returned by the backend. Alternative rejected was optimistic edits with rollback. Owner Adil Tusipov.
8. Session persistence uses secure storage. Alternative rejected was writing the bearer value to shared preferences. Owner Adil Tusipov.
9. The public catalogue receives no authorization header. Alternative rejected was attaching the shelf session to both hosts. Owner Adil Tusipov.
10. The camera output is copied to app documents. Alternative rejected was persisting the image picker’s temporary path. Owner Adil Tusipov.
11. The fake catalogue and shelf have deterministic data and failure injection. Alternative rejected was relying on network access for the demo. Owner Adil Tusipov.
12. Debug allows local HTTP only for the emulator host. Alternative rejected was globally enabling cleartext traffic. Owner Adil Tusipov.
