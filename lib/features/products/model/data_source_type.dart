enum DataSourceType {
  server,
  cache,
}

extension DataSourceTypeX on DataSourceType {
  String get label => switch (this) {
        DataSourceType.server => 'Server',
        DataSourceType.cache => 'Local Cache',
      };
}
