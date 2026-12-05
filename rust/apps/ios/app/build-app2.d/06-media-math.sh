# build-app2 分段 06-media-math：媒体/公式/诊断族（编排入口 build-app2.sh
# 按序 source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）。
# 视频族拆分文件（refactor_godfile_split
# B3 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/video.o"
# 图片页拆分文件（refactor_godfile_split
# B3 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/imgpage.o"
# 诊断管线拆分文件（refactor_godfile_split
# B4 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/diag.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/diagcoverage.o"
# 诊断页拆分文件（refactor_godfile_split
# B4 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/diagview.o"
# 行内标记拆分文件（refactor_godfile_split
# B5 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/marks.o"
# 语言拆分文件（refactor_godfile_split
# B5 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentLang.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/lang.o"
# 语言拆分文件（refactor_godfile_split
# B5 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentDragTarget.swift" \
  "$HERE/MomentBridgeUITestDragCross.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentGestureHint.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentLang.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentLang.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/gesture_hint.o"
# 媒体解码拆分文件（refactor_godfile_split
# B6 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/mediadecode.o"
# 媒体解码拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMediaPin.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/media_pin.o"
# 媒体解码拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMediaBg.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/media_bg.o"
# 媒体解码拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMediaGeneration.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/media_generation.o"
# 媒体解码拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMediaPrefetch.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/media_prefetch.o"
# 媒体解码拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMediaAvatar.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/media_avatar.o"
# 媒体解码拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMediaThumbStore.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/media_thumbstore.o"
# 媒体解码拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentImageLoader.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/image_loader.o"
# 令牌与玻璃拆分文件（refactor_godfile_split
# B7 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentTokens.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/tokens.o"
# MD 渲染拆分文件（refactor_godfile_split
# B8 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/mdviews.o"
# MD 视图拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMdBlockViews.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/md_blockviews.o"
# 公式成像拆分文件（refactor_math_jsc_svg
# §3.3 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/math_engine.o"
# 公式成像拆分文件（refactor_math_jsc_svg
# §3.3 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/math_raster.o"
# 公式成像拆分文件（refactor_math_jsc_svg
# §3.3 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMathStore.swift" \
  "$HERE/MomentMathViews.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/math_store.o"
# 公式成像拆分文件（refactor_math_jsc_svg
# §3.3 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMathViews.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/math_views.o"
