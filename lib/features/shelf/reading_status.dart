enum ReadingStatus {
  planned('Planned'),
  reading('Reading'),
  finished('Finished');

  const ReadingStatus(this.label);
  final String label;
}
