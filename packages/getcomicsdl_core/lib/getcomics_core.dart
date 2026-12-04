// API & Parsing
export 'src/api/getcomics_data_source.dart';
export 'src/api/html_fallback_data_source.dart';
export 'src/api/wp_rest_data_source.dart';
export 'src/parser/post_link_parser.dart';

// Models
export 'src/l10n/core_messages.dart';
export 'src/models/app_settings.dart';
export 'src/models/comic_post.dart';
export 'src/models/download_item.dart';
export 'src/models/download_task.dart';
export 'src/models/history_entry.dart';
export 'src/models/mirror_link.dart';

// Resolvers & DMCA Protection
export 'src/resolver/dmca_detector.dart';
export 'src/resolver/mirror_resolver.dart';
export 'src/resolver/redirect_helper.dart';
export 'src/resolver/resolved_download.dart';

// Organizer & Storage
export 'src/organizer/folder_organizer.dart';
export 'src/storage/app_paths.dart';
export 'src/storage/app_state_store.dart';

// Notifications & Download Engine
export 'src/notification/notification_service.dart';
export 'src/download/download_manager.dart';
export 'src/download/segmented_downloader.dart';
export 'src/batch/batch_downloader.dart';
