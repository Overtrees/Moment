# build-app2 分段 04-scenarios：标题/实况/桥场景族（编排入口 build-app2.sh
# 按序 source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）。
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
  "$HERE/MomentBridgeUITest.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/TitleTextField.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  $COMMON -o "$OUT/title_field.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  $COMMON -o "$OUT/title_caret.o"
# 权限/实况批新文件（LiveOps 封装 / 实况共享属性）：
# 同拆分例，各自以 -primary-file 出一个 .o；其余
# 15 遍已把两文件作次级输入（跨文件符号可见）。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentLiveOps.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  $COMMON -o "$OUT/liveops.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  $COMMON -o "$OUT/liveops_attr.o"
# M3a 批新文件（桥场景库/引擎/journal/量测解析）：
# 同拆分例，以 -primary-file 出一个 .o；其余 18
# 遍已把本文件作次级输入（跨文件符号可见）。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  $COMMON -o "$OUT/bridge_scenarios.o"
# 桥 Scenarios 拆分文件（refactor_godfile_round2 桥核心道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeScenariosEngine.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_engine.o"
# 桥 Scenarios 拆分文件（refactor_godfile_round2 桥核心道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeScenariosCleanup.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_cleanup.o"
# 配对二维码批新文件（配对页 URL → 二维码图纯函
# 数）：同拆分例，以 -primary-file 出一个 .o；其
# 余 19 遍已把它作次级输入（跨文件符号可见）。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeScenariosRead.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_read.o"
# 桥场景读拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeScenariosLang.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_lang.o"
# 配对二维码批新文件（配对页 URL → 二维码图纯函
# 数）：同拆分例，以 -primary-file 出一个 .o；其
# 余 19 遍已把它作次级输入（跨文件符号可见）。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeScenariosOps.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_ops.o"
# 配对二维码批新文件（配对页 URL → 二维码图纯函
# 数）：同拆分例，以 -primary-file 出一个 .o；其
# 余 19 遍已把它作次级输入（跨文件符号可见）。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeScenariosWrite.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_write.o"
# 桥 Scenarios 写族拆分文件（refactor_godfile_round2 设置+写景道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeScenariosWriteDelete.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_write_delete.o"
# 桥 Scenarios 写族拆分文件（refactor_godfile_round2 设置+写景道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeScenariosWriteRecycle.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_write_recycle.o"
# 桥 Scenarios 写族拆分文件（refactor_godfile_round2 设置+写景道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_write_drag.o"
# 跨行选择景新文件（fix_editor_crossline_
# selection）：同拆分例，以 -primary-file 出
# 一个 .o；其余遍已把它作次级输入（跨文件符
# 号可见）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentBridgeExportProbe.swift" \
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
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentBridgeExportProbeBg.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_write_select.o"
# 配对二维码批新文件（配对页 URL → 二维码图纯函
# 数）：同拆分例，以 -primary-file 出一个 .o；其
# 余 19 遍已把它作次级输入（跨文件符号可见）。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeScenariosSnapshot.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_snapshot.o"
# 桥场景快照拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeScenariosRestore.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_restore.o"
# 配对二维码批新文件（配对页 URL → 二维码图纯函
# 数）：同拆分例，以 -primary-file 出一个 .o；其
# 余 19 遍已把它作次级输入（跨文件符号可见）。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeScenariosPerf.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_perf.o"
# 桥场景性能拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeScenariosPerfSeed.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_perfseed.o"
# 配对二维码批新文件（配对页 URL → 二维码图纯函
# 数）：同拆分例，以 -primary-file 出一个 .o；其
# 余 19 遍已把它作次级输入（跨文件符号可见）。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeScenariosTools.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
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
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenarios.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_scenarios_tools.o"
