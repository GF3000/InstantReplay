// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'InstantReplay';

  @override
  String get roleGateTitle => 'Choose a role';

  @override
  String get roleGateSubtitle =>
      'This device will remember it. You can switch later.';

  @override
  String get roleCamera => 'Camera';

  @override
  String get roleCameraDescription =>
      'Records the game and keeps the replay buffer.';

  @override
  String get roleViewer => 'Viewer';

  @override
  String get roleViewerDescription => 'Watches live and saves the plays.';

  @override
  String get labEntry => 'Lab (Phase 0 harness)';

  @override
  String get labUnavailable => 'The lab is only available on Android.';

  @override
  String get switchRole => 'Switch role';

  @override
  String get cameraStarting => 'Starting the camera…';

  @override
  String get cameraPermissionDenied =>
      'InstantReplay needs camera permission to record.';

  @override
  String get cameraNoProfiles =>
      'This device has no supported recording quality.';

  @override
  String cameraStartFailed(String error) {
    return 'The camera could not start: $error';
  }

  @override
  String get cameraRetry => 'Try again';

  @override
  String get cameraProfile => 'Quality';

  @override
  String get cameraStartOperating => 'Start operating';

  @override
  String get cameraOperatingHint => 'Tap anywhere to return to setup';

  @override
  String cameraOperatingStatus(int seconds, int clips, String temperature) {
    return 'REC · buffer $seconds s · outbox $clips · $temperature';
  }

  @override
  String get cameraWaitingForStats => 'Waiting for statistics…';

  @override
  String get cameraStatCamera => 'Camera';

  @override
  String get cameraStatFps => 'Frame rate';

  @override
  String cameraFpsValue(String fps) {
    return '$fps fps';
  }

  @override
  String get cameraStatGaps => 'Frame gaps';

  @override
  String cameraGapsValue(int total, int camera, int gl) {
    return '$total (camera $camera, GL $gl)';
  }

  @override
  String get cameraStatBuffer => 'Buffer';

  @override
  String cameraBufferValue(int seconds, String megabytes) {
    return '$seconds s · $megabytes MB';
  }

  @override
  String get cameraStatOutbox => 'Outbox';

  @override
  String cameraOutboxValue(int clips, String megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      clips,
      locale: localeName,
      other: '$clips clips',
      one: '1 clip',
    );
    return '$_temp0 · $megabytes MB';
  }

  @override
  String get cameraStatThermal => 'Thermal status';

  @override
  String get cameraStatBattery => 'Battery';

  @override
  String cameraBatteryValue(String temperature, String percent, String power) {
    return '$temperature · $percent · $power';
  }

  @override
  String get cameraCharging => 'charging';

  @override
  String get cameraNotCharging => 'not charging';

  @override
  String get cameraNotChargingWarning =>
      'Not charging. Connect power for long sessions.';

  @override
  String get cameraNotificationsDenied =>
      'Notifications are off, so Android will not show the recording notice. Recording still works.';

  @override
  String get cameraErrorsTitle => 'Camera errors';

  @override
  String get cameraDismissErrors => 'Dismiss';

  @override
  String get cameraSaveTestClip => 'Save test clip (last 20 s)';

  @override
  String cameraTestClipSaved(String seconds, String megabytes) {
    return 'Test clip saved: $seconds s, $megabytes MB';
  }

  @override
  String cameraTestClipFailed(String error) {
    return 'Test clip failed: $error';
  }

  @override
  String get thermalNone => 'Normal';

  @override
  String get thermalLight => 'Light';

  @override
  String get thermalModerate => 'Moderate';

  @override
  String get thermalSevere => 'Severe';

  @override
  String get thermalCritical => 'Critical';

  @override
  String get thermalEmergency => 'Emergency';

  @override
  String get thermalShutdown => 'Shutdown';

  @override
  String get viewerConnectTitle => 'Connect to the camera';

  @override
  String get viewerAddressLabel => 'Camera address';

  @override
  String get viewerAddressInvalid =>
      'Enter an address like http://192.168.1.20:8080';

  @override
  String get viewerAddressSubmit => 'Continue';

  @override
  String get viewerScanQr => 'Scan QR';

  @override
  String get viewerScanHint => 'Point at the QR shown on the camera';

  @override
  String get viewerScanNotCamera =>
      'This QR is not from an InstantReplay camera. Keep pointing at the camera\'s QR.';

  @override
  String get viewerScanPermissionDenied =>
      'No camera permission. Type the address, or allow the camera in Settings.';

  @override
  String get viewerCodeTitle => 'Enter the code shown on the camera';

  @override
  String viewerCameraAt(String address) {
    return 'Camera at $address';
  }

  @override
  String get viewerCodeLabel => '6-digit code';

  @override
  String get viewerCodeSubmit => 'Connect';

  @override
  String get viewerCodeWrong =>
      'Wrong code. Check the camera screen and try again.';

  @override
  String get viewerCodeTooManyAttempts =>
      'Too many attempts. Wait a minute and try again.';

  @override
  String get viewerCameraUnreachable =>
      'Cannot reach the camera. Check that both devices are on the same Wi-Fi.';

  @override
  String get viewerSessionExpired =>
      'The camera started a new session. Enter its new code.';

  @override
  String get viewerChangeCamera => 'Change camera';

  @override
  String get viewerLinkConnecting => 'Connecting…';

  @override
  String get viewerLinkReconnecting => 'Reconnecting…';

  @override
  String get viewerLinkIncompatible =>
      'This camera runs another version of InstantReplay. Update both devices.';

  @override
  String get viewerLiveStarting => 'Starting live view…';

  @override
  String get viewerLiveInterrupted => 'Live view interrupted. Restarting…';

  @override
  String get viewerLiveRestart => 'Restart live view';

  @override
  String get viewerStatusRec => 'REC';

  @override
  String get viewerStatusIdle => 'Not recording';

  @override
  String viewerStatusFps(int fps) {
    return '$fps fps';
  }

  @override
  String viewerStatusTemperature(String celsius) {
    return '$celsius °C';
  }

  @override
  String viewerSave(int seconds) {
    return 'SAVE $seconds s';
  }

  @override
  String viewerSaveQuick(int seconds) {
    return '$seconds s';
  }

  @override
  String viewerSaveHint(int seconds) {
    return 'Saves the last seconds plus $seconds s after the tap.';
  }

  @override
  String get viewerSessionOnlyNotice =>
      'Clips stay in this browser tab only. Download the ones you want to keep.';

  @override
  String get viewerClipsEmpty => 'Saved clips appear here.';

  @override
  String get viewerClipRequesting => 'Requesting…';

  @override
  String get viewerClipRecording => 'Recording…';

  @override
  String get viewerClipDownloadingStarted => 'Downloading…';

  @override
  String viewerClipDownloading(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get viewerClipReady => 'Ready';

  @override
  String get viewerClipFailedRequest => 'The camera did not answer';

  @override
  String get viewerClipFailedDownload => 'Download failed';

  @override
  String get viewerClipFailedChecksum => 'The download was corrupted';

  @override
  String get viewerClipExpired => 'Expired on the camera';

  @override
  String get viewerClipRetry => 'Retry';

  @override
  String get viewerClipDownload => 'Download';

  @override
  String get viewerReviewPrevFrame => 'Previous frame';

  @override
  String get viewerReviewZoomReset => 'Reset zoom';

  @override
  String get viewerReviewNextFrame => 'Next frame';

  @override
  String get viewerDraw => 'Draw';

  @override
  String get viewerDrawColor => 'Colour';

  @override
  String get viewerDrawUndo => 'Undo';

  @override
  String get viewerDrawClear => 'Clear drawing';

  @override
  String get viewerDrawDone => 'Done';

  @override
  String get viewerDrawArrow => 'Arrow';

  @override
  String get viewerDrawCircle => 'Circle';

  @override
  String get viewerDrawLine => 'Straight line';

  @override
  String get viewerDrawPen => 'Freehand';

  @override
  String get viewerDrawSelect => 'Select and move';

  @override
  String get viewerDrawEraser => 'Eraser';

  @override
  String get viewerDrawDelete => 'Delete mark';

  @override
  String get viewerDrawThick => 'Thick line';

  @override
  String get viewerReviewPrevClip => 'Previous clip';

  @override
  String get viewerReviewNextClip => 'Next clip';

  @override
  String get viewerReviewPlaylistRestart => 'Watch all again';

  @override
  String viewerReviewPlaylistPosition(int index, int count) {
    return '$index / $count';
  }

  @override
  String get viewerReviewPlay => 'Play';

  @override
  String get viewerReviewPause => 'Pause';

  @override
  String viewerReviewSpeed(double speed) {
    final intl.NumberFormat speedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String speedString = speedNumberFormat.format(speed);

    return '$speedString×';
  }

  @override
  String get viewerReviewError => 'This clip cannot be played here.';

  @override
  String get cameraPairingTitle => 'Connect a viewer';

  @override
  String get cameraPairingCode => 'Pairing code';

  @override
  String get cameraPairingScanHint =>
      'Scan the QR code, or open this address in a browser on the same Wi-Fi:';

  @override
  String get cameraPairingNoNetwork =>
      'No Wi-Fi or hotspot found. Turn on the hotspot or join a Wi-Fi network.';

  @override
  String cameraViewersConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viewers connected',
      one: '1 viewer connected',
      zero: 'No viewers connected',
    );
    return '$_temp0';
  }

  @override
  String cameraOperatingViewers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viewers',
      one: '1 viewer',
    );
    return '$_temp0';
  }

  @override
  String get serverStarting => 'Starting the viewer server…';

  @override
  String serverStartFailed(String error) {
    return 'The viewer server could not start: $error';
  }

  @override
  String get viewerStatusTitle => 'Camera status';

  @override
  String get viewerStatusRecording => 'Recording';

  @override
  String get viewerStatusFpsLabel => 'Frame rate';

  @override
  String get viewerStatusBufferLabel => 'Replay buffer';

  @override
  String viewerStatusSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get viewerStatusPendingLabel => 'Clips pending on the camera';

  @override
  String get viewerStatusTemperatureLabel => 'Temperature';

  @override
  String get viewerStatusBatteryLabel => 'Battery';

  @override
  String viewerStatusBatteryPercent(int percent) {
    return '$percent%';
  }

  @override
  String get viewerStatusCharging => 'charging';

  @override
  String get viewerStatusNotCharging => 'not charging';

  @override
  String get viewerProblemDisconnected => 'Disconnected';

  @override
  String get viewerProblemHot => 'Overheating';

  @override
  String viewerProblemBatteryLow(int percent) {
    return 'Battery $percent%';
  }

  @override
  String viewerClipName(String tag, String time) {
    return '$tag · $time';
  }

  @override
  String viewerClipUntagged(String time) {
    return 'Clip · $time';
  }

  @override
  String viewerClipDuration(int seconds) {
    return '$seconds s';
  }

  @override
  String get viewerClipChangeTag => 'Tag';

  @override
  String get viewerClipNoTag => 'No tag';

  @override
  String get viewerFilterAll => 'All';

  @override
  String get viewerTagDefaultGood => 'Good';

  @override
  String get viewerTagDefaultBad => 'Bad';

  @override
  String get viewerTagDefaultOther => 'Other';

  @override
  String get viewerTagsEdit => 'Edit tags';

  @override
  String get viewerTagsTitle => 'Tags';

  @override
  String get viewerTagsAdd => 'Add tag';

  @override
  String get viewerTagsEmpty => 'No tags. Add one to label your clips.';

  @override
  String get viewerTagEdit => 'Edit tag';

  @override
  String get viewerTagName => 'Name';

  @override
  String get viewerTagColor => 'Colour';

  @override
  String get viewerTagDelete => 'Delete tag';

  @override
  String get viewerTagCancel => 'Cancel';

  @override
  String get viewerTagOk => 'Save';

  @override
  String get cameraAdvanced => 'Advanced';

  @override
  String cameraHotWarning(String level) {
    return 'The phone is hot ($level). Shade it or lower the quality.';
  }

  @override
  String viewerTagDeleted(String name) {
    return '\"$name\" deleted';
  }

  @override
  String get viewerTagUndo => 'Undo';

  @override
  String get recTitle => 'Full recording';

  @override
  String get recRecord => 'Record';

  @override
  String get recResume => 'Resume';

  @override
  String get recPause => 'Pause';

  @override
  String get recFinish => 'Finish';

  @override
  String get recOptions => 'Recording options';

  @override
  String get recFromNow => 'Record from now';

  @override
  String get recResumeFromNow => 'Resume from now';

  @override
  String recIncludeLast(int seconds) {
    return 'Record including the last $seconds s';
  }

  @override
  String recResumeIncludeLast(int seconds) {
    return 'Resume including the last $seconds s';
  }

  @override
  String get recIdle => 'Not recording';

  @override
  String recPaused(String elapsed) {
    return 'Paused · $elapsed';
  }

  @override
  String recPart(int part) {
    return 'part $part';
  }

  @override
  String recRemaining(String time) {
    return '$time left';
  }

  @override
  String recLowSpace(String time) {
    return 'Low space: $time left';
  }

  @override
  String get recLowSpaceUnknown => 'Low space on the camera';

  @override
  String recFree(String gigabytes) {
    return '$gigabytes GB free';
  }

  @override
  String get recFinishTitle => 'Finish the recording?';

  @override
  String recFinishBody(String elapsed) {
    return 'The $elapsed recorded will be saved to the camera\'s gallery (Movies/InstantReplay).';
  }

  @override
  String get recFinishKeep => 'Keep recording';

  @override
  String recSaved(int parts, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other:
          'Recording saved to the camera\'s gallery ($duration, $parts parts)',
      one: 'Recording saved to the camera\'s gallery ($duration)',
    );
    return '$_temp0';
  }

  @override
  String recSavedLowSpace(String duration) {
    return 'The camera ran out of space: the recording stopped and was saved ($duration)';
  }

  @override
  String recSavedError(String duration) {
    return 'The recording stopped because of an error; what was recorded is saved ($duration)';
  }

  @override
  String recRecovered(String duration) {
    return 'Recovered a $duration recording';
  }

  @override
  String get recRecoveredHint =>
      'It was left open when the app closed. It is in the gallery (Movies/InstantReplay).';

  @override
  String get recNoSpace =>
      'Not enough space on the camera to record (it needs 1 GB free)';

  @override
  String recFailed(String message) {
    return 'Recording failed: $message';
  }

  @override
  String get viewerClipSaveToGallery => 'Save to gallery';

  @override
  String get viewerClipShare => 'Share';

  @override
  String get viewerClipSavedToGallery => 'Saved to the gallery';

  @override
  String get viewerClipGalleryDenied => 'No permission to save to the gallery';

  @override
  String get viewerClipExportNoSpace => 'Not enough space on the phone';

  @override
  String get viewerClipExportFailed => 'Couldn\'t export the clip';

  @override
  String get viewerClipsIncompatible =>
      'These clips can\'t be joined: they were recorded with different video settings. Export them as a ZIP instead.';

  @override
  String get viewerExportJoinedDownload => 'One video (download)';

  @override
  String get viewerExportZipDownload => 'ZIP with separate videos (download)';

  @override
  String get libraryTitle => 'Library';

  @override
  String get libraryChangeSession => 'Change session';

  @override
  String get librarySessionLatest => 'Latest session';

  @override
  String get librarySessionContinue => 'Continue';

  @override
  String get librarySessionNew => 'New session';

  @override
  String get librarySessionName => 'Name';

  @override
  String librarySessionDefaultName(String type, String date) {
    return '$type $date';
  }

  @override
  String get librarySessionTemplate => 'Tag template';

  @override
  String get librarySessionStart => 'Start session';

  @override
  String get librarySessionTypeMatch => 'Match';

  @override
  String get librarySessionTypeTraining => 'Training';

  @override
  String get librarySessionTypeOther => 'Other';

  @override
  String librarySessionClips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clips',
      one: '1 clip',
      zero: 'no clips',
    );
    return '$_temp0';
  }

  @override
  String get librarySessionClipsEmpty => 'No clips in this session.';

  @override
  String get libraryEmpty => 'No sessions yet.';

  @override
  String librarySelected(int count) {
    return '$count selected';
  }

  @override
  String get librarySelectAll => 'Select all';

  @override
  String get libraryExport => 'Export';

  @override
  String get libraryExportJoinedGallery => 'One video → gallery';

  @override
  String get libraryExportJoinedShare => 'One video → share';

  @override
  String get libraryExportZip => 'ZIP with separate videos';

  @override
  String get libraryExporting => 'Exporting…';

  @override
  String libraryWatchAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Watch all ($count)',
      one: 'Watch 1 clip',
    );
    return '$_temp0';
  }

  @override
  String get libraryDelete => 'Delete';

  @override
  String libraryDeleteClipsConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count clips? This can\'t be undone.',
      one: 'Delete 1 clip? This can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get libraryDeleteSession => 'Delete session';

  @override
  String libraryDeleteSessionConfirm(String name) {
    return 'Delete \"$name\" and all its clips? This can\'t be undone.';
  }

  @override
  String get libraryTemplatesTitle => 'Tag templates';

  @override
  String get libraryTemplateBuiltIn => 'Built-in';

  @override
  String get libraryTemplateExport => 'Copy as JSON';

  @override
  String get libraryTemplateExported => 'Template copied to the clipboard';

  @override
  String get libraryTemplateImport => 'Import JSON';

  @override
  String get libraryTemplateImportHint =>
      'Paste a template exported from InstantReplay';

  @override
  String libraryTemplateImported(String name) {
    return '\"$name\" imported';
  }

  @override
  String libraryTemplateImportError(String reason) {
    return 'Not a valid template: $reason';
  }

  @override
  String get libraryTemplateDelete => 'Delete template';

  @override
  String get libraryTemplateFootball => 'Football';

  @override
  String get libraryTemplateBasketball => 'Basketball';

  @override
  String get libraryTemplateHandball => 'Handball';

  @override
  String get libraryTemplateHockey => 'Hockey';

  @override
  String get libraryTemplateGeneric => 'Generic';

  @override
  String get libraryTemplateMigrated => 'My tags';

  @override
  String get libraryTagAttack => 'Attack';

  @override
  String get libraryTagDefense => 'Defence';

  @override
  String get libraryTagTransition => 'Transition';

  @override
  String get libraryTagSetPiece => 'Set piece';

  @override
  String get libraryTagGoal => 'Goal';

  @override
  String get libraryTagShot => 'Shot';

  @override
  String get libraryTagFoul => 'Foul';

  @override
  String get libraryTagCorner => 'Corner';

  @override
  String get libraryTagFreeKick => 'Free kick';

  @override
  String get libraryTagTurnover => 'Turnover';

  @override
  String get libraryTagBasket => 'Basket';

  @override
  String get libraryTagThreePointer => '3-pointer';

  @override
  String get libraryTagRebound => 'Rebound';

  @override
  String get libraryTagSteal => 'Steal';

  @override
  String get libraryTagSave => 'Save';

  @override
  String get libraryTagSevenMeters => '7 m throw';

  @override
  String get libraryTagPenalty => 'Penalty';

  @override
  String get viewerNearbyTitle => 'Cameras on this network';

  @override
  String get viewerNearbySearching => 'Looking for cameras…';

  @override
  String get viewerNearbyIncompatible => 'Different InstantReplay version';

  @override
  String get viewerNearbyOther => 'Or connect another way';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSaveSection => 'Save button';

  @override
  String get settingsDefaultDuration => 'Default duration';

  @override
  String get settingsQuickPresets => 'Quick buttons';

  @override
  String settingsQuickPresetsHint(int max) {
    return 'Choose up to $max. Each one saves at once with its own duration.';
  }

  @override
  String settingsPostRoll(int seconds) {
    return 'Post-roll: $seconds s';
  }

  @override
  String get settingsPostRollHint =>
      'Seconds still recorded after you tap Save.';

  @override
  String get settingsDisplaySection => 'Display';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsSystem => 'System';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsStorageSection => 'Storage';

  @override
  String get settingsStorageClips => 'Saved clips';

  @override
  String settingsStorageUsage(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clips',
      one: '1 clip',
    );
    return '$size in $_temp0';
  }

  @override
  String get settingsStorageUnavailable => 'Could not read the storage used.';

  @override
  String viewerClipDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get viewerClipUndo => 'Undo';

  @override
  String get viewerTagPanelTitle => 'Tag this play';

  @override
  String get viewerTagPanelClose => 'Close';

  @override
  String get cameraMode => 'Mode';

  @override
  String get cameraModeReplay => 'Replay';

  @override
  String get cameraModeBroadcast => 'Broadcast (beta)';

  @override
  String get cameraModeBroadcastHint =>
      'Experimental: streams to YouTube Live with a scoreboard that viewers control. Clips keep working.';

  @override
  String get cameraModeLocked =>
      'Stop the stream to change the mode or the profile.';

  @override
  String get broadcastTitle => 'YouTube stream';

  @override
  String get broadcastStateIdle => 'Off air';

  @override
  String get broadcastStateConnecting => 'Connecting…';

  @override
  String get broadcastStateLive => 'Live';

  @override
  String get broadcastStateReconnecting => 'Reconnecting…';

  @override
  String get broadcastStateFailed => 'Failed';

  @override
  String get broadcastNotConfigured => 'Enter the stream key first';

  @override
  String broadcastReady(int kbps) {
    return 'Ready · $kbps kbps';
  }

  @override
  String broadcastBitrate(String mbps) {
    return '$mbps Mbps';
  }

  @override
  String get broadcastStart => 'Go live';

  @override
  String get broadcastStop => 'Stop';

  @override
  String get broadcastStopTitle => 'Stop the stream?';

  @override
  String get broadcastStopBody =>
      'The YouTube stream ends for everyone watching it.';

  @override
  String get broadcastStopKeep => 'Keep streaming';

  @override
  String get broadcastSettings => 'Stream settings';

  @override
  String get broadcastServer => 'Server';

  @override
  String get broadcastKey => 'Stream key';

  @override
  String broadcastKeyKeep(String hint) {
    return 'Leave empty to keep •••• $hint';
  }

  @override
  String get broadcastKeyHelp =>
      'In YouTube Studio: Create > Go live > Stream key.';

  @override
  String get broadcastKeyShow => 'Show the key';

  @override
  String get broadcastKeyHide => 'Hide the key';

  @override
  String get broadcastPaste => 'Paste';

  @override
  String broadcastBitrateLabel(int kbps) {
    return 'Video bitrate: $kbps kbps';
  }

  @override
  String get broadcastAudio => 'Sound from the microphone';

  @override
  String get broadcastCancel => 'Cancel';

  @override
  String get broadcastSave => 'Save';

  @override
  String broadcastFailed(String message) {
    return 'Could not stream: $message';
  }

  @override
  String get broadcastMicDenied =>
      'Microphone not allowed: streaming without sound';

  @override
  String get broadcastNotBroadcastMode => 'The camera is not in broadcast mode';

  @override
  String get scoreboardTitle => 'Scoreboard';

  @override
  String scoreboardHalf(int period) {
    return '${period}H';
  }

  @override
  String scoreboardPlus(String team) {
    return 'Add a point to $team';
  }

  @override
  String scoreboardMinus(String team) {
    return 'Take a point from $team';
  }

  @override
  String get scoreboardStartClock => 'Start the clock';

  @override
  String get scoreboardPauseClock => 'Stop the clock';

  @override
  String get scoreboardSetClock => 'Set the clock';

  @override
  String get scoreboardHoldToSetClock => 'Press and hold the clock to set it';

  @override
  String get scoreboardMinutes => 'Minutes';

  @override
  String get scoreboardSeconds => 'Seconds';

  @override
  String get scoreboardMore => 'Period, show and settings';

  @override
  String get scoreboardHidden => 'Scoreboard hidden';

  @override
  String scoreboardGoToPeriod(String period) {
    return 'Go to $period';
  }

  @override
  String scoreboardBackToPeriod(String period) {
    return 'Back to $period';
  }

  @override
  String scoreboardPeriodConfirmTitle(String period) {
    return 'Go to $period?';
  }

  @override
  String scoreboardPeriodConfirmBody(String time) {
    return 'The clock stops and goes to $time.';
  }

  @override
  String get scoreboardPeriodConfirm => 'Change period';

  @override
  String get scoreboardSize => 'Scoreboard size';

  @override
  String get scoreboardSizeSmall => 'Small';

  @override
  String get scoreboardSizeMedium => 'Medium';

  @override
  String get scoreboardSizeLarge => 'Large';

  @override
  String get panelsTitle => 'Panels';

  @override
  String get panelLive => 'Live view';

  @override
  String get panelScoreboard => 'Scoreboard';

  @override
  String get panelReplays => 'Replays';

  @override
  String get panelsNothingShown =>
      'Everything is hidden. Use the panels button at the top to show the live view, the scoreboard or replays.';

  @override
  String get cameraScoreboardControls => 'Scoreboard controls';

  @override
  String get cameraConnectViewer => 'Connect a viewer';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomReset => 'Back to 1×';

  @override
  String get switchRoleTitle => 'Switch role?';

  @override
  String get switchRoleBroadcastBody =>
      'The camera is streaming. Switching role ends the stream on YouTube and disconnects every viewer.';

  @override
  String get switchRoleViewerBody =>
      'You are connected to the camera. Switching role closes the live view and this connection.';

  @override
  String switchRoleViewersBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count viewers are connected. Switching role stops the camera and disconnects them.',
      one:
          'A viewer is connected. Switching role stops the camera and disconnects it.',
    );
    return '$_temp0';
  }

  @override
  String get clipReserveTitle => 'Replay reserve';

  @override
  String get clipReserveOff =>
      'Off: the camera deletes each clip once it is on the tablet.';

  @override
  String clipReserveHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The camera keeps the last $count clips so they can go on air.',
      one: 'The camera keeps the last clip so it can go on air.',
    );
    return '$_temp0';
  }

  @override
  String get clipReserveLess => 'Fewer';

  @override
  String get clipReserveMore => 'More';

  @override
  String get clipReserveDone => 'Done';

  @override
  String get clipOnCamera => 'On the camera';

  @override
  String get broadcastReplayScoreboard => 'Scoreboard during replays';

  @override
  String get broadcastReplayScoreboardHint =>
      'Off: a replay on air shows only its REPLAY badge.';

  @override
  String get roleBroadcast => 'Broadcast';

  @override
  String get roleBroadcastEntry => 'Broadcast a match · beta';

  @override
  String get roleBroadcastDescription =>
      'Streams to YouTube with a scoreboard and replays.';

  @override
  String get checkTitle => 'Before going live';

  @override
  String get checkKeyOk => 'Streams with the saved stream key';

  @override
  String get checkKeyMissing => 'No YouTube stream key yet';

  @override
  String get checkKeyAction => 'Add';

  @override
  String get checkQualityUnknown => 'Quality: the camera is starting';

  @override
  String checkQualityOk(String profile) {
    return 'Quality $profile';
  }

  @override
  String checkQualityLow(String profile) {
    return 'Quality $profile: YouTube looks better at 1080p';
  }

  @override
  String get checkQualityAction => 'Use 1080p';

  @override
  String get checkInternetOk => 'Internet reachable';

  @override
  String get checkInternetMissing =>
      'No Internet: use Wi-Fi with Internet, or share mobile data';

  @override
  String get checkInternetChecking => 'Checking Internet…';

  @override
  String get checkPowerOk => 'Charging';

  @override
  String get checkPowerMissing => 'Not charging: plug it in for a whole match';

  @override
  String get checkMicOk => 'Microphone allowed';

  @override
  String get checkMicMissing =>
      'Microphone not allowed: the stream will be silent';

  @override
  String get checkMicAction => 'Allow';

  @override
  String get broadcastMicMute => 'Mute the microphone on air';

  @override
  String get broadcastMicUnmute => 'Turn the microphone on air on';

  @override
  String get broadcastMicNextStream =>
      'No microphone permission yet: it will be on air from the next stream';

  @override
  String get scoreboardSet => 'Set';

  @override
  String get scoreboardVisible => 'On screen';

  @override
  String get scoreboardReset => 'Reset';

  @override
  String get scoreboardResetTitle => 'Reset the scoreboard?';

  @override
  String get scoreboardResetBody =>
      'Scores back to 0, first period and the clock reset. Team names and settings stay.';

  @override
  String get scoreboardSettings => 'Scoreboard settings';

  @override
  String get scoreboardHome => 'Home';

  @override
  String get scoreboardAway => 'Away';

  @override
  String get scoreboardTeamName => 'Name (up to 5 letters)';

  @override
  String scoreboardTeamColor(String team) {
    return 'Color of $team';
  }

  @override
  String get scoreboardPeriods => 'Periods';

  @override
  String get scoreboardPeriodMinutes => 'Minutes per period';

  @override
  String get scoreboardClockDirection => 'Clock';

  @override
  String get scoreboardCountUp => 'Counts up';

  @override
  String get scoreboardCountDown => 'Counts down';

  @override
  String get replayLabelOnAir => 'REPLAY';

  @override
  String get replayOnAir => 'REPLAY ON AIR';

  @override
  String get replayBackToLive => 'Back to live';

  @override
  String get replaySpeed => 'Replay speed';

  @override
  String get replayChoiceTitle => 'Where to watch the play?';

  @override
  String get replayChoiceTablet => 'Only on this tablet';

  @override
  String get replayChoiceAir => 'Also on air';

  @override
  String get replayNotLive => 'The stream is not on';

  @override
  String get replayUnavailable => 'This clip is no longer on the camera';

  @override
  String replayFailed(String message) {
    return 'Could not put the replay on air: $message';
  }

  @override
  String get broadcastModeKey => 'Stream key';

  @override
  String get broadcastModeAccount => 'YouTube account';

  @override
  String get youtubeAccountHelp =>
      'Sign in with the channel\'s Google account: the app creates the live (title and visibility), sends the key to the Camera, and the live starts and ends by itself with the stream.';

  @override
  String get youtubeSignIn => 'Sign in with Google';

  @override
  String get youtubeSignOut => 'Sign out';

  @override
  String get youtubeWillCreate => 'Saving creates a new live on the channel.';

  @override
  String get youtubeTitle => 'Title';

  @override
  String get youtubeDescription => 'Description';

  @override
  String get youtubePrivacy => 'Visibility';

  @override
  String get youtubePrivacyPublic => 'Public';

  @override
  String get youtubePrivacyUnlisted => 'Unlisted';

  @override
  String get youtubePrivacyPrivate => 'Private';

  @override
  String youtubeDefaultTitle(String date) {
    return 'Match $date';
  }

  @override
  String get youtubeLifeReady =>
      'Ready: goes live as soon as the stream arrives';

  @override
  String get youtubeLifeStarting => 'YouTube is starting the live';

  @override
  String get youtubeLifeLive => 'Live on YouTube';

  @override
  String get youtubeLifeComplete => 'Finished: saving creates a new live';

  @override
  String get youtubeIngestGood => 'YouTube is receiving the stream';

  @override
  String get youtubeIngestBad =>
      'YouTube is receiving the stream with problems';

  @override
  String get youtubeIngestNone => 'YouTube is not receiving anything';

  @override
  String get youtubeCopyLink => 'Copy link';

  @override
  String get youtubeLinkCopied => 'Link copied';

  @override
  String get youtubeRefresh => 'Refresh';

  @override
  String get youtubeNewLive => 'New live';

  @override
  String get youtubeErrorLiveNotEnabled =>
      'This channel can\'t go live yet. Enable it in YouTube Studio > Go live (it can take 24 h).';

  @override
  String get youtubeErrorQuota =>
      'The YouTube API daily quota is used up. Use a stream key for now.';

  @override
  String get youtubeErrorForbidden => 'YouTube refused access. Sign in again.';

  @override
  String get youtubeErrorNetwork =>
      'Can\'t reach YouTube. Check the internet connection.';

  @override
  String youtubeErrorSignIn(String message) {
    return 'Couldn\'t sign in: $message';
  }

  @override
  String youtubeErrorApi(String message) {
    return 'YouTube error: $message';
  }

  @override
  String get youtubeQr => 'QR';

  @override
  String get youtubeQrTitle => 'Watch the live';

  @override
  String get youtubeQrClose => 'Close';

  @override
  String get youtubeNeedSignIn =>
      'The stream goes to your YouTube account: sign in again in the stream settings, or switch to Stream key.';

  @override
  String get youtubeShare => 'Share';

  @override
  String get reviewDraw => 'Draw';

  @override
  String get reviewDrawActive => 'Drawing on';

  @override
  String get reviewChangeTag => 'Tag & note';

  @override
  String get reviewExport => 'Export';

  @override
  String get reviewMore => 'More';

  @override
  String get reviewTrim => 'Trim';

  @override
  String get reviewTrimActive => 'Trimming';

  @override
  String get reviewTrimStart => 'Start here';

  @override
  String get reviewTrimEnd => 'End here';

  @override
  String get reviewTrimReset => 'Whole clip';

  @override
  String get reviewTrimDone => 'Done';

  @override
  String get reviewTrimHint =>
      'Go to a frame and mark where the clip starts or ends. The video is not cut: the whole clip stays.';

  @override
  String reviewTrimRange(String start, String end, String length) {
    return '$start – $end · $length';
  }

  @override
  String get reviewAirSend => 'Air replay';

  @override
  String get reviewAirStop => 'Take off air';

  @override
  String get reviewOnAirBanner => 'ON AIR · YOUTUBE SEES IT';

  @override
  String reviewClipOf(int index, int count) {
    return 'clip $index of $count';
  }

  @override
  String reviewFrameCounter(int frame, int total) {
    return 'F $frame / $total';
  }

  @override
  String get reviewFrameBack => '−1 fr';

  @override
  String get reviewFrameForward => '+1 fr';

  @override
  String get reviewLoading => 'Loading the clip…';

  @override
  String get reviewRetry => 'Retry';

  @override
  String get reviewToolArrow => 'Arrow';

  @override
  String get reviewToolCircle => 'Circle';

  @override
  String get reviewToolLine => 'Line';

  @override
  String get reviewToolPen => 'Pen';

  @override
  String get reviewToolEraser => 'Eraser';

  @override
  String get reviewToolSelect => 'Move';

  @override
  String get reviewThick => 'Thick';

  @override
  String get reviewUndo => 'Undo';

  @override
  String get reviewClearAll => 'Clear';

  @override
  String get reviewDeleteMark => 'Delete';

  @override
  String get reviewDone => 'Done';

  @override
  String get connectStepCamera => 'Camera';

  @override
  String get connectStepCode => 'Code';

  @override
  String get connectStepSession => 'Session';

  @override
  String get connectScanSubtitle => 'It\'s on the camera\'s screen';

  @override
  String get connectManual => 'Type the address by hand';

  @override
  String get connectCodeHint => 'The 6 big digits under the camera\'s QR';

  @override
  String get connectOtherCamera => 'Choose another camera';

  @override
  String connectPickerConnectedTo(String name) {
    return 'Connected to $name';
  }

  @override
  String get connectPickerQuestion => 'What are you recording?';

  @override
  String get connectPickerContinue => 'Continue this session';

  @override
  String get connectPickerNewMatch => 'New match';

  @override
  String get connectPickerNewTraining => 'New training';

  @override
  String get connectPickerNewOther => 'Other session';

  @override
  String get connectPickerNameHint => 'Empty: type and date';

  @override
  String get libFilterAll => 'All';

  @override
  String get libFilterMatches => 'Matches';

  @override
  String get libFilterTrainings => 'Training';

  @override
  String get libSelect => 'Select';

  @override
  String get libSelectCancel => 'Cancel';

  @override
  String libExportCount(int count) {
    return 'Export $count';
  }

  @override
  String get libShare => 'Share';

  @override
  String get libEmptyHint => 'Clips you save live appear here.';

  @override
  String get libFilterEmpty => 'Nothing with this filter.';

  @override
  String get libError => 'Couldn\'t open the library';

  @override
  String get libRetry => 'Retry';

  @override
  String get libTemplatesBuiltIn => 'Built-in';

  @override
  String get libTemplatesImported => 'Imported';

  @override
  String get liveSaveTitle => 'Save play';

  @override
  String liveSaveSubtitle(int seconds, int post) {
    return 'the last $seconds s and $post s more';
  }

  @override
  String get liveOnAirBadge => 'LIVE';

  @override
  String get liveNoSoundBadge => 'STREAM WITHOUT SOUND';

  @override
  String get liveMicOpen => 'Mic on';

  @override
  String get liveMicClosed => 'Mic off';

  @override
  String get liveMenu => 'Menu';

  @override
  String get liveRestart => 'Restart';

  @override
  String get liveClipsEmptyHint => 'Tap Save play right after a good moment.';

  @override
  String get liveTagPanelTitle => 'Saved · what was it?';

  @override
  String get liveTagPanelDetails => 'Player / note';

  @override
  String get clipSheetDone => 'Done';

  @override
  String get clipPlayer => 'Player';

  @override
  String get clipNote => 'Note';

  @override
  String get clipClear => 'Clear';

  @override
  String get libSearchHint => 'Search player, note or tag';

  @override
  String get libColTime => 'Time';

  @override
  String get libColTag => 'Tag';

  @override
  String get libColPlayer => 'Player';

  @override
  String get libColNote => 'Note';

  @override
  String get libNoMatches => 'No clips match';

  @override
  String get libClearFilters => 'Clear filters';

  @override
  String get libEditDetails => 'Tag, player and note';

  @override
  String libSortBy(String column) {
    return 'Sort by $column';
  }

  @override
  String get livePlayClip => 'Watch';

  @override
  String liveTeams(String home, String away) {
    return '$home vs $away';
  }

  @override
  String get liveGlanceTitle => 'Match at a glance';

  @override
  String get liveGlanceHint => 'Tap a mark to review it';

  @override
  String get camWhatYouTubeSees => 'What YouTube sees';

  @override
  String get camNoSound => 'NO SOUND';

  @override
  String get camStreamTitle => 'Stream';

  @override
  String get camOnAirYouTube => 'Live on YouTube';

  @override
  String get camOnAirFor => 'on air';

  @override
  String get camMbps => 'Mbps';

  @override
  String get camViewersLabel => 'viewers';

  @override
  String get camStopStream => 'Stop streaming';

  @override
  String get camStopShort => 'Stop';

  @override
  String get camMicOpen => 'Microphone on';

  @override
  String get camMicOpenHint => 'Tap to turn it off';

  @override
  String get camMicClosed => 'Microphone off';

  @override
  String get camMicClosedHint => 'YouTube hears nothing · tap to turn it on';

  @override
  String get camTileTemperature => 'Temperature';

  @override
  String get camTileMemory => 'Memory';

  @override
  String get camTileViewers => 'Viewers';

  @override
  String get camTileOutbox => 'To send';

  @override
  String get camTileCharging => 'Charging';

  @override
  String camConnectViewerSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count connected',
      one: '1 connected',
      zero: 'nobody connected',
    );
    return 'QR and code · $_temp0';
  }

  @override
  String get camPairSheetSub =>
      'Scan it from InstantReplay on the bench tablet or phone';

  @override
  String get camPairOrCode => 'Or type this code in the viewer';

  @override
  String get camConnectedNow => 'Connected now';

  @override
  String get camClose => 'Close';

  @override
  String get camShareLive => 'Share the live';

  @override
  String get camShareLiveSub => 'YouTube link for families';

  @override
  String get camShareSheetSub =>
      'Scan it with the phone camera: it opens the live on YouTube';

  @override
  String get camShareHint =>
      '“Share…” opens WhatsApp, email and the other apps on the phone.';

  @override
  String get camShareAction => 'Share…';

  @override
  String get camPrivacyChangeHint => 'Change it in Prepare the stream.';

  @override
  String get camPrepareStream => 'Prepare the stream';

  @override
  String get camBlackScreen => 'Black screen';

  @override
  String get camScoreboardShort => 'Scoreboard';

  @override
  String get camReadyTitle => 'Ready to go live';

  @override
  String get camReadySub => 'Everything is checked. Go live when you want.';

  @override
  String get camAmberHint => 'Amber warnings do not stop you from going live.';

  @override
  String get camOperatingTitle => 'Recording · screen off to save battery';

  @override
  String get camSavedForNext => 'Saved for the next match';

  @override
  String get camTabDestination => 'Destination';

  @override
  String get camTabDestinationSub => 'YouTube · account or key';

  @override
  String get camTabImage => 'Picture and sound';

  @override
  String get camTabImageSub => 'Quality and microphone';

  @override
  String get camTabReplays => 'Replays';

  @override
  String get camTabReplaysSub => 'How they look on air';

  @override
  String get camStepImage => 'Picture';

  @override
  String get camStepCheck => 'Check';

  @override
  String get camWhereStream => 'Where does it go?';

  @override
  String get camQualityTitle => 'Picture quality';

  @override
  String get camQualityLow => 'Saver';

  @override
  String get camQualityNormal => 'Normal';

  @override
  String get camQualityHigh => 'High';

  @override
  String get camQualityLowSub => 'mobile data';

  @override
  String get camQualityNormalSub => 'recommended';

  @override
  String get camQualityHighSub => 'good Wi-Fi';

  @override
  String camQualityPerHour(String gigabytes) {
    return '≈ $gigabytes GB per hour';
  }

  @override
  String get camQualityAuto =>
      'If the connection drops, the stream lowers the quality by itself so it does not cut.';

  @override
  String get camFineTune => 'Fine tune';

  @override
  String get camSoundTitle => 'Sound';

  @override
  String get camMicTitle => 'Camera microphone';

  @override
  String get camMicSub => 'Sound of the venue. You can mute it on air.';

  @override
  String get camReplaysTitle => 'How replays look';

  @override
  String get camGoLiveNow => 'Start streaming';

  @override
  String get camGoLiveLast => 'Go live, like last time';

  @override
  String get camNext => 'Next';

  @override
  String get camSummary => 'SUMMARY';

  @override
  String get camSumKey => 'Key';

  @override
  String camSumYouTube(String privacy) {
    return 'YouTube · $privacy';
  }

  @override
  String get camSumReplay => 'Replay';

  @override
  String get camSumScoreboardOn => 'with scoreboard';

  @override
  String get camSumScoreboardOff => 'badge only';

  @override
  String get camYes => 'Yes';

  @override
  String get camNo => 'No';

  @override
  String get camWhoCanSee => 'Who can see it';

  @override
  String get camPrivacyPublicSub => 'Anyone can find it';

  @override
  String get camPrivacyUnlistedSub => 'Only with the link';

  @override
  String get camPrivacyPrivateSub => 'Only your account';

  @override
  String get camBack => 'Back';

  @override
  String get sbPageTitle => 'Broadcast scoreboard';

  @override
  String get sbStyle => 'Style';

  @override
  String get sbClassic => 'Classic';

  @override
  String get sbClassicSub => 'A thin bar. Names up to 5 letters.';

  @override
  String get sbPlate => 'Plate';

  @override
  String get sbPlateSub => 'Two rows. Full names up to 16 letters.';

  @override
  String get sbBanner => 'Banner';

  @override
  String get sbBannerSub =>
      'A wide bar with a big score and the clock below. 3-letter names.';

  @override
  String get sbBannerCut =>
      'The Banner style cuts names to 3 letters. The Plate shows them in full.';

  @override
  String get sbPosition => 'Position on screen';

  @override
  String get sbPositionTopLeft => 'Top left';

  @override
  String get sbPositionTopCenter => 'Top centre';

  @override
  String get sbPositionTopRight => 'Top right';

  @override
  String get sbPositionBottomLeft => 'Bottom left';

  @override
  String get sbPositionBottomCenter => 'Bottom centre';

  @override
  String get sbPositionBottomRight => 'Bottom right';

  @override
  String get sbShowPeriod => 'Show the period';

  @override
  String get sbShowPeriodSub => 'Turn it off to show only the clock';

  @override
  String get sbDefault => 'DEFAULT';

  @override
  String get sbClassicCut =>
      'The Classic style cuts names to 5 letters. Plate shows them in full.';

  @override
  String get sbPreview => 'PREVIEW';

  @override
  String get sbHomeTeam => 'Home team';

  @override
  String get sbAwayTeam => 'Away team';

  @override
  String get sbTeamName => 'Name';

  @override
  String get sbSizeOnScreen => 'Size on screen';

  @override
  String get sbMatch => 'Match';

  @override
  String get sbReplayBadge => 'REPLAY';

  @override
  String get sbClockStart => 'Start clock';

  @override
  String get sbClockPause => 'Pause clock';

  @override
  String get camShareLoading => 'Preparing the YouTube link…';

  @override
  String get camShareLoadingSub =>
      'It takes a few seconds the first time; then it opens at once.';

  @override
  String get camShareRetry => 'Try again';

  @override
  String get sbVisibility => 'What shows';

  @override
  String get sbOnAir => 'Scoreboard on air';

  @override
  String get sbOnAirSub => 'Turn it off to stream without a scoreboard';

  @override
  String get sbControls => 'Scoreboard controls on this screen';

  @override
  String get sbControlsSub => 'Hide them when someone else keeps the score';

  @override
  String get sbChangeColour => 'Change colour';

  @override
  String get camInfoTitle => 'Camera status';

  @override
  String get camRecordingTitle => 'Camera recording';

  @override
  String get camSameWifi =>
      'Viewers must be on the same Wi-Fi network as this camera, or connected to its hotspot.';

  @override
  String get connectSameWifi =>
      'This device and the camera must be on the same Wi-Fi network (or this device on the camera\'s hotspot).';

  @override
  String get settingsAppTitle => 'App settings';

  @override
  String get viewerThisScreen => 'This screen';

  @override
  String get viewerSaveButtons => 'Save buttons';

  @override
  String checkAccountOk(String email) {
    return 'Streams to the YouTube account $email';
  }

  @override
  String get checkAccountSignIn => 'Sign in to the YouTube account to stream';

  @override
  String get liveMicClosedBadge => 'MIC CLOSED';

  @override
  String ytAccountCheckChannel(String channel) {
    return 'Streams to the YouTube channel $channel';
  }

  @override
  String get ytAccountKeyLocked =>
      'You\'re using your YouTube account. Sign out to stream with a key.';

  @override
  String get ytAccountOrUseKey => 'Or sign out and stream with a stream key.';

  @override
  String get ytAccountErrorQuota => 'The YouTube API daily quota is used up.';

  @override
  String get reviewColourRed => 'red';

  @override
  String get reviewColourYellow => 'yellow';

  @override
  String get reviewColourWhite => 'white';

  @override
  String get reviewColourBlue => 'blue';

  @override
  String get reviewColourBlack => 'black';

  @override
  String get liveOnYouTubeBadge => 'ON AIR';

  @override
  String get ytRemoteOrUseKey =>
      'Or sign out on the Camera and stream with a stream key.';

  @override
  String get ytRemoteNeedSignIn =>
      'The stream goes to the Camera\'s YouTube account: sign in again on the Camera, or switch to Stream key.';

  @override
  String get ytRemoteNoCamera =>
      'The Camera didn\'t answer. Check the connection and try again.';

  @override
  String get ytRemoteUnavailable =>
      'This Camera can\'t use a YouTube account. Use a stream key.';

  @override
  String get ytRemoteKeyLocked =>
      'The Camera is using its YouTube account. To stream with a key, sign out on the Camera.';

  @override
  String get ytRemoteSignInHelp =>
      'The YouTube account is set up on the Camera: sign in with Google there, once. Meanwhile you can stream with a key.';

  @override
  String get ytRemoteOnCamera => 'Signed in on the Camera';

  @override
  String get ytDestKey => 'Streams with a manual key';
}
