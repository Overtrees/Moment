# build-app2 分段 02-bridge：桥核心与工具族（编排入口 build-app2.sh
# 按序 source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）。
# MCP 桥六文件（M1，plan_app_mcp_bridge.md §9.2）：
# 同拆分例，各自以 -primary-file 出一个 .o。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_protocol.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_transport.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridge.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentBridgeTools.swift" \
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
  $COMMON -o "$OUT/bridge.o"
# 桥拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePairing.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_pairing.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_tools.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeReadTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_readtools.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeWriteSupport.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_writesupport.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeEditorTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_editortools.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeWriteTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_writetools.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeSettingsTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_settingstools.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_ops.o"
# 桥运维拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeOpsCommand.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/bridge_opscommand.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_settings.o"
# 编辑器转场宿主（0.9.50 呈现重构）：同拆分例，
# 以 -primary-file 出 transition.o。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/transition.o"
# 编辑器转场拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentEditorSeatNav.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/editor_seatnav.o"
# 编辑器转场拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentEditorTransitionHost.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
<<<<<<< HEAD
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorAccessory.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
=======
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosPerf.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentSettingsWeather.swift" "$HERE/MomentSettingsGestures.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdBlockViews.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeScenariosPerfSeed.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
>>>>>>> audit/f10-enter-route-20261205
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" \
  $COMMON -o "$OUT/editor_transitionhost.o"
