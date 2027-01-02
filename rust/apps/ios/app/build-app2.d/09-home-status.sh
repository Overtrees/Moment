# build-app2 分段 09-home-status：首页/状态栏族（编排入口 build-app2.sh
# 按序 source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）。
# 图标集单源文件（图标批 refactor/icons-single-
# source 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/icons.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentPermIcons.swift" "$HERE/MomentIcons.swift" \
  "$HERE/MomentIconPack.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/perm_icons.o"
# 首页族文件（上帝文件拆分 B15 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentHome.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/home.o"
# sim 场景注册表（合流立）：primary 一遍，生产无旗空编。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simscenes.o"
# 键盘白角 sim 景分册（2026-12-15 合流拆分体量锁）：primary 一遍，生产无旗空编。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simkbscenes.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simkbcorner.o"
# 首页网格列数景（线 M SZ216 拆 MomentSimHomeGrid 入册）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simhomegrid.o"

# 网格左滑景面（SZ216 拆 MomentSimHomeGridSwipe 入册）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGrid.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simhomegridswipe.o"

# 竖屏 List 左滑景（fix_listswipe_phase3_frame SZ216 拆 MomentSimHomeListSwipe 入册）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentSimHomeListSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGrid.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simhomelistswipe.o"

# 网格卡左滑揭示面（线 V SZ216 拆 MomentHomeGridSwipe 入册）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentLibraryWatchdog.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimWatchdog.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/gridswipe.o"

# SZ216 体量拆分（合流 1.3.7/188）：MomentSimKbCornerDump.swift 自 MomentSimKbCornerScenes.swift 迁出、primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simkbcornerdump.o"
# SZ216 体量拆分（合流 1.3.7/188）：MomentSimSearchRotate.swift 自 MomentSimKbCornerScenes.swift 迁出、primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simsearchrotate.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simauditmd.o"
# SZ216 体量拆分（合流 1.3.7/187）：MomentSimSlashSeq.swift 自 MomentSimAuditMd.swift 迁出、primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simslashseq.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simauditplain.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimSettle.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simsettle.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simnext.o"
# 已有笔记混排真点景分册（SZ216 拆分 2026-12-19 自 MomentSimNext 迁出）primary 遍，式样同 simnext。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simexistingblock.o"
# 光标对齐/回车跳段首复现景分册（repro/ios-caret-enter 2026-12-14）primary 遍，式样同 simnext。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/caretenter.o"
# SZ216 体量拆分（2026-12-20）：MomentSimCaretAnchor.swift 自 MomentSimCaretEnter.swift 迁出、primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/caretanchor.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/caretanchormeasure.o"
# compose-real 真键组字景（2026-12-28 立项）：MomentSimComposeReal.swift primary 一遍（sim 守卫，生产空对象）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/composereal.o"
# SZ216 体量拆分（合流 1.3.7/187）：MomentSimKbAvoid.swift 自 MomentSimCaretEnter.swift 迁出、primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simkbavoid.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simwatchdog.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simkbemptytail.o"
# 斜杠插图避让景分册（SZ216 拆 MomentSimKbSlashInsert 入册）primary 遍，式样同 simkbavoid。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simkbslashinsert.o"
# 混排标记/行首矩阵复现景分册（repro/ios-mix-head-bold 2026-12-14）primary 遍，式样同 caretenter。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/mixheadbold.o"
# MomentSimLineXA.swift（线X路A 入册）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simlinexa.o"
# MomentSimLineXC1.swift（线X路C1 入册）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simlinexc1.o"


# 撤销补齐量测景（fix_ios_undo_blocks 立）：同 sim 件例以 -primary-file 出一个 .o。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/undoblocks.o"
# MomentSimLineXC2（线X路C2 入册）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/linexc2.o"
# MomentSimLineXB.swift（线X路B 入册）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimLineXB.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/sim_linex_b.o"


# 加粗光标跳首行量测景（fix_ios_bold_caret_jump_head 立）：同 sim 件例以 -primary-file 出一个 .o。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/caretjump.o"
# 背景色保持景分册（SZ216 拆 MomentSimBgColorHold 入册）primary 遍，式样同 caretjump。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bgcolorhold.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bgpopflush.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/calloutparity.o"
# 首页滚动性能件（fix_home_scroll_perf 立）：帧量测/分桶/卡派生缓存，同拆分例以 -primary-file 出一个 .o；其余各遍已把它作次级文件收录。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/homeperf.o"
# 首页浮动页眉件（fix_home_scroll_perf 立）：页眉订阅粒度拆分，同拆分例以 -primary-file 出一个 .o；其余各遍已把它作次级文件收录。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/homeheader.o"
# 首页行集派生核心（fix_single_delete_crash 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/homerows.o"
# 头像长按识别拆分文件（fix_avatar_longpress_dead 立）：同拆分例，以 -primary-file 出一个 .o；其余各遍已把它作次级文件收录。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/avatarpress.o"
# 桥实况调度纯核心拆分文件（fix_live_activity_scheduling 立）：同拆分例，以 -primary-file 出一个 .o；其余各遍已把它作次级文件收录。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/liveactivity.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentImageViews.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/imgviews.o"
# 图片视图拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentMemoBackground.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/memo_background.o"
# 开屏独立承载拆分文件（fix_statusbar_dynamic
# 立）：primary 一遍。（状态栏采样两文件的
# primary 遍已随采样整套去除拆除，remove_
# statusbar_sampling。）
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/splash_host.o"
# 入树等待共享工具新文件（补丁债偿还批一 A-5：
# ViewTreeWait 逐帧复查单点）：同拆分例，以
# -primary-file 出一个 .o；其余各遍已把它作次
# 级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/treewait.o"
# 块型分类表新文件（补丁债偿还批二 A-3/A-2：
# BlockKind 分类表 + CardFace 面型派生）：同拆
# 分例，以 -primary-file 出一个 .o；其余各遍
# 已把它作次级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/blockkind.o"
# 状态栏判定引擎新文件（impl_statusbar_native_
# adaptation：相对明度判定 + 去抖/驻留/淡变状
# 态机）：同拆分例，以 -primary-file 出一个
# .o；其余各遍已把它作次级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/statusbar_engine.o"
# 状态栏根容器新文件（impl_statusbar_native_
# adaptation：全应用唯一状态栏回答者）：同拆
# 分例，以 -primary-file 出一个 .o；其余各遍
# 已把它作次级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/statusbar_root.o"
# 状态栏像素保底新文件（impl_statusbar_native_
# adaptation：CGImage 点取 / CALayer 离屏 /
# 视频帧三采样器）：同拆分例，以 -primary-file
# 出一个 .o；其余各遍已把它作次级输入。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/statusbar_pixel.o"
# 新建空笔记丢弃机制（empty-new-note 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/emptynote.o"
# 新建空笔记丢弃景（empty-note 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simemptynote.o"

# 自验批景（selfverify 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simselfverify.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
-primary-file "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simbridgescenes.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentHome.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/simsubpageaudit.o"
# SZ216 拆分新文件 primary 遍（体量锁拆册入册）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" \
  "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" \
  "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" \
  "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" \
  "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" \
  "$HERE/MomentExportFiles.swift" \
  "$HERE/MomentExportStyles.swift" \
  "$HERE/MomentExportChrome.swift" \
  "$HERE/MomentExportInlines.swift" \
  "$HERE/MomentExportBlocks.swift" \
  "$HERE/MomentExportHtml.swift" \
  "$HERE/MomentExportMarkdown.swift" \
  "$HERE/MomentExportImageOptions.swift" \
  "$HERE/MomentExportPanel.swift" \
  "$HERE/MomentExportPdf.swift" \
  "$HERE/MomentExportSharePreview.swift" \
  "$HERE/MomentBridgeExportProbe.swift" \
  "$HERE/MomentBridgeExportProbeFixture.swift" \
  "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentExportPdfDraw.swift" \
  "$HERE/MomentExportPdfDrawBlocks.swift" \
  "$HERE/MomentExportPdfDrawFlow.swift" \
  "$HERE/MomentExportPdfDrawMedia.swift" \
  "$HERE/MomentExportPdfDrawMd.swift" \
  "$HERE/MomentBridgeExportProbeBg.swift" \
  "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentBridgeExportProbeHeader.swift" \
  "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" \
  "$HERE/MomentSpotlight.swift" \
  "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" \
  "$HERE/MomentAtomKind.swift" \
  "$HERE/MomentDuoRail.swift" \
  "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" \
  "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorUI.swift" \
  "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" \
  "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentSimScenes.swift" \
  "$HERE/MomentSimKbScenes.swift" \
  "$HERE/MomentSimHomeGrid.swift" \
  "$HERE/MomentSimKbCornerScenes.swift" \
  "$HERE/MomentSimKbCornerDump.swift" \
  "$HERE/MomentSimSearchRotate.swift" \
  "$HERE/MomentSimAuditMd.swift" \
  "$HERE/MomentSimSlashSeq.swift" \
  "$HERE/MomentSimAuditPlain.swift" \
  "$HERE/MomentSimSettle.swift" \
  "$HERE/MomentSimNext.swift" \
  "$HERE/MomentSimExistingBlock.swift" \
  "$HERE/MomentSimCaretEnter.swift" \
  "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" \
  "$HERE/MomentSimKbAvoid.swift" \
  "$HERE/MomentSimKbEmptyTail.swift" \
  "$HERE/MomentSimWatchdog.swift" \
  "$HERE/MomentSimKbSlashInsert.swift" \
  "$HERE/MomentSimMixHeadBold.swift" \
  "$HERE/MomentSimLineXA.swift" \
  "$HERE/MomentSimLineXC1.swift" \
  "$HERE/MomentSimUndoBlocks.swift" \
  "$HERE/MomentSimLineXC2.swift" \
  "$HERE/MomentSimCaretJump.swift" \
  "$HERE/MomentSimBgColorHold.swift" \
  "$HERE/MomentSimBgPopFlush.swift" \
  "$HERE/MomentSimCalloutParity.swift" \
  "$HERE/MomentEmptyNote.swift" \
  "$HERE/MomentSimEmptyNote.swift" \
  "$HERE/MomentSimSelfVerify.swift" \
  "$HERE/MomentSimBridgeScenes.swift" \
  "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" \
  "$HERE/MomentHomeDerive.swift" \
  "$HERE/MomentHomeAvatar.swift" \
  "$HERE/MomentHomeScroll.swift" \
  "$HERE/MomentHomeListRows.swift" \
  "$HERE/MomentHomeGrid.swift" \
  "$HERE/MomentHomeGridEmpty.swift" \
  "$HERE/MomentHomeMultiSelect.swift" \
  "$HERE/MomentHomeMultiExportOptions.swift" \
  "$HERE/MomentMultiExportCore.swift" \
  "$HERE/MomentLibraryLoad.swift" \
  "$HERE/MomentLibraryDeletion.swift" \
  "$HERE/MomentLibraryPersist.swift" \
  "$HERE/MomentLibraryBackup.swift" \
  "$HERE/MomentLibraryMdImport.swift" \
  "$HERE/MomentLibraryLinks.swift" \
  "$HERE/MomentEditorBlockRow.swift" \
  "$HERE/MomentEditorHeader.swift" \
  "$HERE/MomentEditorHeaderCapsule.swift" \
  "$HERE/MomentEditorMenus.swift" \
  "$HERE/MomentEditorMdBar.swift" \
  "$HERE/MomentEditorModelMd.swift" \
  "$HERE/MomentEditorModelMdEnter.swift" \
  "$HERE/MomentScalarGrapheme.swift" \
  "$HERE/MomentEditorMdPreviewMap.swift" \
  "$HERE/MomentMdTextGroupView.swift" \
  "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" \
  "$HERE/MomentSimLineXB.swift" \
  "$HERE/MomentEditorModelMdHandoff.swift" \
  "$HERE/MomentEditorModelMixMap.swift" \
  "$HERE/MomentEditorModelHistory.swift" \
  "$HERE/MomentEditorModelHistorySlash.swift" \
  "$HERE/MomentEditorBg.swift" \
  "$HERE/MomentEditorModelBlocks.swift" \
  "$HERE/MomentEditorModelNav.swift" \
  "$HERE/MomentEditorModelSlash.swift" \
  "$HERE/MomentEditorModelSlashDetect.swift" \
  "$HERE/MomentEditorModelSlashCmds.swift" \
  "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentEditorModelDragExport.swift" \
  "$HERE/MomentBridgeScenariosRead.swift" \
  "$HERE/MomentBridgeScenariosOps.swift" \
  "$HERE/MomentBridgeScenariosWrite.swift" \
  "$HERE/MomentBridgeScenariosWriteDelete.swift" \
  "$HERE/MomentBridgeScenariosWriteRecycle.swift" \
  "$HERE/MomentBridgeScenariosWriteDrag.swift" \
  "$HERE/MomentBridgeScenariosSnapshot.swift" \
  "$HERE/MomentBridgeScenariosTools.swift" \
  "$HERE/MomentBridgeUITestEditor.swift" \
  "$HERE/MomentBridgeUITestHashtag.swift" \
  "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentBridgeUITestMath.swift" \
  "$HERE/MomentBridgeUITestBlocks.swift" \
  "$HERE/MomentBridgeUITestImage.swift" \
  "$HERE/MomentBridgeUITestHome.swift" \
  "$HERE/MomentBridgeUITestCover.swift" \
  "$HERE/MomentBridgeUITestSettings.swift" \
  "$HERE/MomentBridgeUITestChrome.swift" \
  "$HERE/MomentBridgeUITestMedia.swift" \
  "$HERE/MomentSettingsBackup.swift" \
  "$HERE/MomentBridgePluginPhase3.swift" \
  "$HERE/MomentUserGuide.swift" \
  "$HERE/MomentSettingsLanguage.swift" \
  "$HERE/MomentSettingsAdvanced.swift" \
  "$HERE/MomentBridgeUITestFixture.swift" \
  "$HERE/MomentBridgeUITestDriver.swift" \
  "$HERE/MomentBridgeUITestDriverRun.swift" \
  "$HERE/MomentBridgeScenariosEngine.swift" \
  "$HERE/MomentBridgeScenariosCleanup.swift" \
  "$HERE/MomentBridgeUITestGallery.swift" \
  "$HERE/MomentBridgeUITestProbes.swift" \
  "$HERE/MomentMediaPin.swift" \
  "$HERE/MomentMediaBg.swift" \
  "$HERE/MomentMediaGeneration.swift" \
  "$HERE/MomentMediaPrefetch.swift" \
  "$HERE/MomentMediaAvatar.swift" \
  "$HERE/MomentMediaThumbStore.swift" \
  "$HERE/MomentImageLoader.swift" \
  "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" \
  "$HERE/MomentBridgeWriteSupport.swift" \
  "$HERE/MomentBridgeEditorTools.swift" \
  "$HERE/MomentBridgeWriteTools.swift" \
  "$HERE/MomentBridgeCrypto.swift" \
  "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentBridgeBatch.swift" \
  "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" \
  "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" \
  "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" \
  "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" \
  "$HERE/MomentBridgeEvents.swift" \
  "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" \
  "$HERE/MomentBridgeSettingsTools.swift" \
  "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentAttachmentBlocks.swift" \
  "$HERE/MomentLibraryTypes.swift" \
  "$HERE/MomentLibrarySeed.swift" \
  "$HERE/MomentEditorViewPanels.swift" \
  "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" \
  "$HERE/MomentEditorViewContent.swift" \
  "$HERE/MomentEditorCaretFollow.swift" \
  "$HERE/MomentBridgeScenariosRestore.swift" \
  "$HERE/MomentBridgeUITestSlash.swift" \
  "$HERE/MomentBridgeUITestEnterSplit.swift" \
  "$HERE/MomentBridgeUITestMdDualState.swift" \
  "$HERE/MomentBridgeUITestMdDualStateCycles.swift" \
  "$HERE/MomentBridgeUITestMathSteps.swift" \
  "$HERE/MomentBridgeUITestSettingsRoutes.swift" \
  "$HERE/MomentBridgeUITestTapMatrix.swift" \
  "$HERE/MomentBridgeUITestCoverBucket.swift" \
  "$HERE/MomentEditorSeatNav.swift" \
  "$HERE/MomentEditorTransitionHost.swift" \
  "$HERE/MomentNavSwipeBack.swift" \
  "$HERE/MomentBridgeUITestBg.swift" \
  "$HERE/MomentBridgeUITestBgSheet.swift" \
  "$HERE/MomentBridgeUITestTitle.swift" \
  "$HERE/MomentMemoBackground.swift" \
  "$HERE/MomentBridgePairing.swift" \
  "$HERE/MomentBridgeUITestHomeActions.swift" \
  "$HERE/MomentBridgeUITestUndoTail.swift" \
  "$HERE/MomentEditorTextCoordinator.swift" \
  "$HERE/MomentMdSingleHost.swift" \
  "$HERE/MomentMdSingleHostPieces.swift" \
  "$HERE/MomentBridgeScenariosLang.swift" \
  "$HERE/MomentEditorBlockRowDrag.swift" \
  "$HERE/MomentBridgeOpsCommand.swift" \
  "$HERE/MomentSplash.swift" \
  "$HERE/MomentGestureHint.swift" \
  "$HERE/MomentDragTarget.swift" \
  "$HERE/MomentBridgeUITestDragCross.swift" \
  "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentEditorInline.swift" \
  "$HERE/MomentEditorInlineHighlight.swift" \
  "$HERE/MomentEditorRunMap.swift" \
  "$HERE/MomentEditorRunView.swift" \
  "$HERE/MomentEditorRunCoordinator.swift" \
  "$HERE/MomentEditorRunPaste.swift" \
  "$HERE/MomentEditorRunSpan.swift" \
  "$HERE/MomentEditorRunKeys.swift" \
  "$HERE/MomentEditorRunLayout.swift" \
  "$HERE/MomentEditorRunLayoutFill.swift" \
  "$HERE/MomentEditorRunSig.swift" \
  "$HERE/MomentEditorRunDecor.swift" \
  "$HERE/MomentEditorRunRow.swift" \
  "$HERE/MomentHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeListSwipe.swift" \
  -primary-file "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_scope_editor.o"
# SZ216 拆分新文件 primary 遍（体量锁拆册入册）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" \
  "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" \
  "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" \
  "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" \
  "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" \
  "$HERE/MomentExportFiles.swift" \
  "$HERE/MomentExportStyles.swift" \
  "$HERE/MomentExportChrome.swift" \
  "$HERE/MomentExportInlines.swift" \
  "$HERE/MomentExportBlocks.swift" \
  "$HERE/MomentExportHtml.swift" \
  "$HERE/MomentExportMarkdown.swift" \
  "$HERE/MomentExportImageOptions.swift" \
  "$HERE/MomentExportPanel.swift" \
  "$HERE/MomentExportPdf.swift" \
  "$HERE/MomentExportSharePreview.swift" \
  "$HERE/MomentBridgeExportProbe.swift" \
  "$HERE/MomentBridgeExportProbeFixture.swift" \
  "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentExportPdfDraw.swift" \
  "$HERE/MomentExportPdfDrawBlocks.swift" \
  "$HERE/MomentExportPdfDrawFlow.swift" \
  "$HERE/MomentExportPdfDrawMedia.swift" \
  "$HERE/MomentExportPdfDrawMd.swift" \
  "$HERE/MomentBridgeExportProbeBg.swift" \
  "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentBridgeExportProbeHeader.swift" \
  "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" \
  "$HERE/MomentSpotlight.swift" \
  "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" \
  "$HERE/MomentAtomKind.swift" \
  "$HERE/MomentDuoRail.swift" \
  "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" \
  "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorUI.swift" \
  "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" \
  "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentSimScenes.swift" \
  "$HERE/MomentSimKbScenes.swift" \
  "$HERE/MomentSimHomeGrid.swift" \
  "$HERE/MomentSimKbCornerScenes.swift" \
  "$HERE/MomentSimKbCornerDump.swift" \
  "$HERE/MomentSimSearchRotate.swift" \
  "$HERE/MomentSimAuditMd.swift" \
  "$HERE/MomentSimSlashSeq.swift" \
  "$HERE/MomentSimAuditPlain.swift" \
  "$HERE/MomentSimSettle.swift" \
  "$HERE/MomentSimNext.swift" \
  "$HERE/MomentSimExistingBlock.swift" \
  "$HERE/MomentSimCaretEnter.swift" \
  "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" \
  "$HERE/MomentSimKbAvoid.swift" \
  "$HERE/MomentSimKbEmptyTail.swift" \
  "$HERE/MomentSimWatchdog.swift" \
  "$HERE/MomentSimKbSlashInsert.swift" \
  "$HERE/MomentSimMixHeadBold.swift" \
  "$HERE/MomentSimLineXA.swift" \
  "$HERE/MomentSimLineXC1.swift" \
  "$HERE/MomentSimUndoBlocks.swift" \
  "$HERE/MomentSimLineXC2.swift" \
  "$HERE/MomentSimCaretJump.swift" \
  "$HERE/MomentSimBgColorHold.swift" \
  "$HERE/MomentSimBgPopFlush.swift" \
  "$HERE/MomentSimCalloutParity.swift" \
  "$HERE/MomentEmptyNote.swift" \
  "$HERE/MomentSimEmptyNote.swift" \
  "$HERE/MomentSimSelfVerify.swift" \
  "$HERE/MomentSimBridgeScenes.swift" \
  "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" \
  "$HERE/MomentHomeDerive.swift" \
  "$HERE/MomentHomeAvatar.swift" \
  "$HERE/MomentHomeScroll.swift" \
  "$HERE/MomentHomeListRows.swift" \
  "$HERE/MomentHomeGrid.swift" \
  "$HERE/MomentHomeGridEmpty.swift" \
  "$HERE/MomentHomeMultiSelect.swift" \
  "$HERE/MomentHomeMultiExportOptions.swift" \
  "$HERE/MomentMultiExportCore.swift" \
  "$HERE/MomentLibraryLoad.swift" \
  "$HERE/MomentLibraryDeletion.swift" \
  "$HERE/MomentLibraryPersist.swift" \
  "$HERE/MomentLibraryBackup.swift" \
  "$HERE/MomentLibraryMdImport.swift" \
  "$HERE/MomentLibraryLinks.swift" \
  "$HERE/MomentEditorBlockRow.swift" \
  "$HERE/MomentEditorHeader.swift" \
  "$HERE/MomentEditorHeaderCapsule.swift" \
  "$HERE/MomentEditorMenus.swift" \
  "$HERE/MomentEditorMdBar.swift" \
  "$HERE/MomentEditorModelMd.swift" \
  "$HERE/MomentEditorModelMdEnter.swift" \
  "$HERE/MomentScalarGrapheme.swift" \
  "$HERE/MomentEditorMdPreviewMap.swift" \
  "$HERE/MomentMdTextGroupView.swift" \
  "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" \
  "$HERE/MomentSimLineXB.swift" \
  "$HERE/MomentEditorModelMdHandoff.swift" \
  "$HERE/MomentEditorModelMixMap.swift" \
  "$HERE/MomentEditorModelHistory.swift" \
  "$HERE/MomentEditorModelHistorySlash.swift" \
  "$HERE/MomentEditorBg.swift" \
  "$HERE/MomentEditorModelBlocks.swift" \
  "$HERE/MomentEditorModelNav.swift" \
  "$HERE/MomentEditorModelSlash.swift" \
  "$HERE/MomentEditorModelSlashDetect.swift" \
  "$HERE/MomentEditorModelSlashCmds.swift" \
  "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentEditorModelDragExport.swift" \
  "$HERE/MomentBridgeScenariosRead.swift" \
  "$HERE/MomentBridgeScenariosOps.swift" \
  "$HERE/MomentBridgeScenariosWrite.swift" \
  "$HERE/MomentBridgeScenariosWriteDelete.swift" \
  "$HERE/MomentBridgeScenariosWriteRecycle.swift" \
  "$HERE/MomentBridgeScenariosWriteDrag.swift" \
  "$HERE/MomentBridgeScenariosSnapshot.swift" \
  "$HERE/MomentBridgeScenariosTools.swift" \
  "$HERE/MomentBridgeUITestEditor.swift" \
  "$HERE/MomentBridgeUITestHashtag.swift" \
  "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentBridgeUITestMath.swift" \
  "$HERE/MomentBridgeUITestBlocks.swift" \
  "$HERE/MomentBridgeUITestImage.swift" \
  "$HERE/MomentBridgeUITestHome.swift" \
  "$HERE/MomentBridgeUITestCover.swift" \
  "$HERE/MomentBridgeUITestSettings.swift" \
  "$HERE/MomentBridgeUITestChrome.swift" \
  "$HERE/MomentBridgeUITestMedia.swift" \
  "$HERE/MomentSettingsBackup.swift" \
  "$HERE/MomentBridgePluginPhase3.swift" \
  "$HERE/MomentUserGuide.swift" \
  "$HERE/MomentSettingsLanguage.swift" \
  "$HERE/MomentSettingsAdvanced.swift" \
  "$HERE/MomentBridgeUITestFixture.swift" \
  "$HERE/MomentBridgeUITestDriver.swift" \
  "$HERE/MomentBridgeUITestDriverRun.swift" \
  "$HERE/MomentBridgeScenariosEngine.swift" \
  "$HERE/MomentBridgeScenariosCleanup.swift" \
  "$HERE/MomentBridgeUITestGallery.swift" \
  "$HERE/MomentBridgeUITestProbes.swift" \
  "$HERE/MomentMediaPin.swift" \
  "$HERE/MomentMediaBg.swift" \
  "$HERE/MomentMediaGeneration.swift" \
  "$HERE/MomentMediaPrefetch.swift" \
  "$HERE/MomentMediaAvatar.swift" \
  "$HERE/MomentMediaThumbStore.swift" \
  "$HERE/MomentImageLoader.swift" \
  "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" \
  "$HERE/MomentBridgeWriteSupport.swift" \
  "$HERE/MomentBridgeEditorTools.swift" \
  "$HERE/MomentBridgeWriteTools.swift" \
  "$HERE/MomentBridgeCrypto.swift" \
  "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentBridgeBatch.swift" \
  "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" \
  "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" \
  "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" \
  "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" \
  "$HERE/MomentBridgeEvents.swift" \
  "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" \
  "$HERE/MomentBridgeSettingsTools.swift" \
  "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentAttachmentBlocks.swift" \
  "$HERE/MomentLibraryTypes.swift" \
  "$HERE/MomentLibrarySeed.swift" \
  "$HERE/MomentEditorViewPanels.swift" \
  "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" \
  "$HERE/MomentEditorViewContent.swift" \
  "$HERE/MomentEditorCaretFollow.swift" \
  "$HERE/MomentBridgeScenariosRestore.swift" \
  "$HERE/MomentBridgeUITestSlash.swift" \
  "$HERE/MomentBridgeUITestEnterSplit.swift" \
  "$HERE/MomentBridgeUITestMdDualState.swift" \
  "$HERE/MomentBridgeUITestMdDualStateCycles.swift" \
  "$HERE/MomentBridgeUITestMathSteps.swift" \
  "$HERE/MomentBridgeUITestSettingsRoutes.swift" \
  "$HERE/MomentBridgeUITestTapMatrix.swift" \
  "$HERE/MomentBridgeUITestCoverBucket.swift" \
  "$HERE/MomentEditorSeatNav.swift" \
  "$HERE/MomentEditorTransitionHost.swift" \
  "$HERE/MomentNavSwipeBack.swift" \
  "$HERE/MomentBridgeUITestBg.swift" \
  "$HERE/MomentBridgeUITestBgSheet.swift" \
  "$HERE/MomentBridgeUITestTitle.swift" \
  "$HERE/MomentMemoBackground.swift" \
  "$HERE/MomentBridgePairing.swift" \
  "$HERE/MomentBridgeUITestHomeActions.swift" \
  "$HERE/MomentBridgeUITestUndoTail.swift" \
  "$HERE/MomentEditorTextCoordinator.swift" \
  "$HERE/MomentMdSingleHost.swift" \
  "$HERE/MomentMdSingleHostPieces.swift" \
  "$HERE/MomentBridgeScenariosLang.swift" \
  "$HERE/MomentEditorBlockRowDrag.swift" \
  "$HERE/MomentBridgeOpsCommand.swift" \
  "$HERE/MomentSplash.swift" \
  "$HERE/MomentGestureHint.swift" \
  "$HERE/MomentDragTarget.swift" \
  "$HERE/MomentBridgeUITestDragCross.swift" \
  "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentEditorInline.swift" \
  "$HERE/MomentEditorInlineHighlight.swift" \
  "$HERE/MomentEditorRunMap.swift" \
  "$HERE/MomentEditorRunView.swift" \
  "$HERE/MomentEditorRunCoordinator.swift" \
  "$HERE/MomentEditorRunPaste.swift" \
  "$HERE/MomentEditorRunSpan.swift" \
  "$HERE/MomentEditorRunKeys.swift" \
  "$HERE/MomentEditorRunLayout.swift" \
  "$HERE/MomentEditorRunLayoutFill.swift" \
  "$HERE/MomentEditorRunSig.swift" \
  "$HERE/MomentEditorRunDecor.swift" \
  "$HERE/MomentEditorRunRow.swift" \
  "$HERE/MomentHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  -primary-file "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_toolsets.o"
# SZ216 拆分新文件 primary 遍（体量锁拆册入册）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" \
  "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" \
  "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" \
  "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" \
  "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" \
  "$HERE/MomentExportFiles.swift" \
  "$HERE/MomentExportStyles.swift" \
  "$HERE/MomentExportChrome.swift" \
  "$HERE/MomentExportInlines.swift" \
  "$HERE/MomentExportBlocks.swift" \
  "$HERE/MomentExportHtml.swift" \
  "$HERE/MomentExportMarkdown.swift" \
  "$HERE/MomentExportImageOptions.swift" \
  "$HERE/MomentExportPanel.swift" \
  "$HERE/MomentExportPdf.swift" \
  "$HERE/MomentExportSharePreview.swift" \
  "$HERE/MomentBridgeExportProbe.swift" \
  "$HERE/MomentBridgeExportProbeFixture.swift" \
  "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentExportPdfDraw.swift" \
  "$HERE/MomentExportPdfDrawBlocks.swift" \
  "$HERE/MomentExportPdfDrawFlow.swift" \
  "$HERE/MomentExportPdfDrawMedia.swift" \
  "$HERE/MomentExportPdfDrawMd.swift" \
  "$HERE/MomentBridgeExportProbeBg.swift" \
  "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentBridgeExportProbeHeader.swift" \
  "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" \
  "$HERE/MomentSpotlight.swift" \
  "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" \
  "$HERE/MomentAtomKind.swift" \
  "$HERE/MomentDuoRail.swift" \
  "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" \
  "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorUI.swift" \
  "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" \
  "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentSimScenes.swift" \
  "$HERE/MomentSimKbScenes.swift" \
  "$HERE/MomentSimHomeGrid.swift" \
  "$HERE/MomentSimKbCornerScenes.swift" \
  "$HERE/MomentSimKbCornerDump.swift" \
  "$HERE/MomentSimSearchRotate.swift" \
  "$HERE/MomentSimAuditMd.swift" \
  "$HERE/MomentSimSlashSeq.swift" \
  "$HERE/MomentSimAuditPlain.swift" \
  "$HERE/MomentSimSettle.swift" \
  "$HERE/MomentSimNext.swift" \
  "$HERE/MomentSimExistingBlock.swift" \
  "$HERE/MomentSimCaretEnter.swift" \
  "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" \
  "$HERE/MomentSimKbAvoid.swift" \
  "$HERE/MomentSimKbEmptyTail.swift" \
  "$HERE/MomentSimWatchdog.swift" \
  "$HERE/MomentSimKbSlashInsert.swift" \
  "$HERE/MomentSimMixHeadBold.swift" \
  "$HERE/MomentSimLineXA.swift" \
  "$HERE/MomentSimLineXC1.swift" \
  "$HERE/MomentSimUndoBlocks.swift" \
  "$HERE/MomentSimLineXC2.swift" \
  "$HERE/MomentSimCaretJump.swift" \
  "$HERE/MomentSimBgColorHold.swift" \
  "$HERE/MomentSimBgPopFlush.swift" \
  "$HERE/MomentSimCalloutParity.swift" \
  "$HERE/MomentEmptyNote.swift" \
  "$HERE/MomentSimEmptyNote.swift" \
  "$HERE/MomentSimSelfVerify.swift" \
  "$HERE/MomentSimBridgeScenes.swift" \
  "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" \
  "$HERE/MomentHomeDerive.swift" \
  "$HERE/MomentHomeAvatar.swift" \
  "$HERE/MomentHomeScroll.swift" \
  "$HERE/MomentHomeListRows.swift" \
  "$HERE/MomentHomeGrid.swift" \
  "$HERE/MomentHomeGridEmpty.swift" \
  "$HERE/MomentHomeMultiSelect.swift" \
  "$HERE/MomentHomeMultiExportOptions.swift" \
  "$HERE/MomentMultiExportCore.swift" \
  "$HERE/MomentLibraryLoad.swift" \
  "$HERE/MomentLibraryDeletion.swift" \
  "$HERE/MomentLibraryPersist.swift" \
  "$HERE/MomentLibraryBackup.swift" \
  "$HERE/MomentLibraryMdImport.swift" \
  "$HERE/MomentLibraryLinks.swift" \
  "$HERE/MomentEditorBlockRow.swift" \
  "$HERE/MomentEditorHeader.swift" \
  "$HERE/MomentEditorHeaderCapsule.swift" \
  "$HERE/MomentEditorMenus.swift" \
  "$HERE/MomentEditorMdBar.swift" \
  "$HERE/MomentEditorModelMd.swift" \
  "$HERE/MomentEditorModelMdEnter.swift" \
  "$HERE/MomentScalarGrapheme.swift" \
  "$HERE/MomentEditorMdPreviewMap.swift" \
  "$HERE/MomentMdTextGroupView.swift" \
  "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" \
  "$HERE/MomentSimLineXB.swift" \
  "$HERE/MomentEditorModelMdHandoff.swift" \
  "$HERE/MomentEditorModelMixMap.swift" \
  "$HERE/MomentEditorModelHistory.swift" \
  "$HERE/MomentEditorModelHistorySlash.swift" \
  "$HERE/MomentEditorBg.swift" \
  "$HERE/MomentEditorModelBlocks.swift" \
  "$HERE/MomentEditorModelNav.swift" \
  "$HERE/MomentEditorModelSlash.swift" \
  "$HERE/MomentEditorModelSlashDetect.swift" \
  "$HERE/MomentEditorModelSlashCmds.swift" \
  "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentEditorModelDragExport.swift" \
  "$HERE/MomentBridgeScenariosRead.swift" \
  "$HERE/MomentBridgeScenariosOps.swift" \
  "$HERE/MomentBridgeScenariosWrite.swift" \
  "$HERE/MomentBridgeScenariosWriteDelete.swift" \
  "$HERE/MomentBridgeScenariosWriteRecycle.swift" \
  "$HERE/MomentBridgeScenariosWriteDrag.swift" \
  "$HERE/MomentBridgeScenariosSnapshot.swift" \
  "$HERE/MomentBridgeScenariosTools.swift" \
  "$HERE/MomentBridgeUITestEditor.swift" \
  "$HERE/MomentBridgeUITestHashtag.swift" \
  "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentBridgeUITestMath.swift" \
  "$HERE/MomentBridgeUITestBlocks.swift" \
  "$HERE/MomentBridgeUITestImage.swift" \
  "$HERE/MomentBridgeUITestHome.swift" \
  "$HERE/MomentBridgeUITestCover.swift" \
  "$HERE/MomentBridgeUITestSettings.swift" \
  "$HERE/MomentBridgeUITestChrome.swift" \
  "$HERE/MomentBridgeUITestMedia.swift" \
  "$HERE/MomentSettingsBackup.swift" \
  "$HERE/MomentBridgePluginPhase3.swift" \
  "$HERE/MomentUserGuide.swift" \
  "$HERE/MomentSettingsLanguage.swift" \
  "$HERE/MomentSettingsAdvanced.swift" \
  "$HERE/MomentBridgeUITestFixture.swift" \
  "$HERE/MomentBridgeUITestDriver.swift" \
  "$HERE/MomentBridgeUITestDriverRun.swift" \
  "$HERE/MomentBridgeScenariosEngine.swift" \
  "$HERE/MomentBridgeScenariosCleanup.swift" \
  "$HERE/MomentBridgeUITestGallery.swift" \
  "$HERE/MomentBridgeUITestProbes.swift" \
  "$HERE/MomentMediaPin.swift" \
  "$HERE/MomentMediaBg.swift" \
  "$HERE/MomentMediaGeneration.swift" \
  "$HERE/MomentMediaPrefetch.swift" \
  "$HERE/MomentMediaAvatar.swift" \
  "$HERE/MomentMediaThumbStore.swift" \
  "$HERE/MomentImageLoader.swift" \
  "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" \
  "$HERE/MomentBridgeWriteSupport.swift" \
  "$HERE/MomentBridgeEditorTools.swift" \
  "$HERE/MomentBridgeWriteTools.swift" \
  "$HERE/MomentBridgeCrypto.swift" \
  "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentBridgeBatch.swift" \
  "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" \
  "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" \
  "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" \
  "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" \
  "$HERE/MomentBridgeEvents.swift" \
  "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" \
  "$HERE/MomentBridgeSettingsTools.swift" \
  "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentAttachmentBlocks.swift" \
  "$HERE/MomentLibraryTypes.swift" \
  "$HERE/MomentLibrarySeed.swift" \
  "$HERE/MomentEditorViewPanels.swift" \
  "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" \
  "$HERE/MomentEditorViewContent.swift" \
  "$HERE/MomentEditorCaretFollow.swift" \
  "$HERE/MomentBridgeScenariosRestore.swift" \
  "$HERE/MomentBridgeUITestSlash.swift" \
  "$HERE/MomentBridgeUITestEnterSplit.swift" \
  "$HERE/MomentBridgeUITestMdDualState.swift" \
  "$HERE/MomentBridgeUITestMdDualStateCycles.swift" \
  "$HERE/MomentBridgeUITestMathSteps.swift" \
  "$HERE/MomentBridgeUITestSettingsRoutes.swift" \
  "$HERE/MomentBridgeUITestTapMatrix.swift" \
  "$HERE/MomentBridgeUITestCoverBucket.swift" \
  "$HERE/MomentEditorSeatNav.swift" \
  "$HERE/MomentEditorTransitionHost.swift" \
  "$HERE/MomentNavSwipeBack.swift" \
  "$HERE/MomentBridgeUITestBg.swift" \
  "$HERE/MomentBridgeUITestBgSheet.swift" \
  "$HERE/MomentBridgeUITestTitle.swift" \
  "$HERE/MomentMemoBackground.swift" \
  "$HERE/MomentBridgePairing.swift" \
  "$HERE/MomentBridgeUITestHomeActions.swift" \
  "$HERE/MomentBridgeUITestUndoTail.swift" \
  "$HERE/MomentEditorTextCoordinator.swift" \
  "$HERE/MomentMdSingleHost.swift" \
  "$HERE/MomentMdSingleHostPieces.swift" \
  "$HERE/MomentBridgeScenariosLang.swift" \
  "$HERE/MomentEditorBlockRowDrag.swift" \
  "$HERE/MomentBridgeOpsCommand.swift" \
  "$HERE/MomentSplash.swift" \
  "$HERE/MomentGestureHint.swift" \
  "$HERE/MomentDragTarget.swift" \
  "$HERE/MomentBridgeUITestDragCross.swift" \
  "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentEditorInline.swift" \
  "$HERE/MomentEditorInlineHighlight.swift" \
  "$HERE/MomentEditorRunMap.swift" \
  "$HERE/MomentEditorRunView.swift" \
  "$HERE/MomentEditorRunCoordinator.swift" \
  "$HERE/MomentEditorRunPaste.swift" \
  "$HERE/MomentEditorRunSpan.swift" \
  "$HERE/MomentEditorRunKeys.swift" \
  "$HERE/MomentEditorRunLayout.swift" \
  "$HERE/MomentEditorRunLayoutFill.swift" \
  "$HERE/MomentEditorRunSig.swift" \
  "$HERE/MomentEditorRunDecor.swift" \
  "$HERE/MomentEditorRunRow.swift" \
  "$HERE/MomentHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  -primary-file "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/editor_findbar.o"
# SZ216 拆分新文件 primary 遍（体量锁拆册入册）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" \
  "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" \
  "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" \
  "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" \
  "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" \
  "$HERE/MomentExportFiles.swift" \
  "$HERE/MomentExportStyles.swift" \
  "$HERE/MomentExportChrome.swift" \
  "$HERE/MomentExportInlines.swift" \
  "$HERE/MomentExportBlocks.swift" \
  "$HERE/MomentExportHtml.swift" \
  "$HERE/MomentExportMarkdown.swift" \
  "$HERE/MomentExportImageOptions.swift" \
  "$HERE/MomentExportPanel.swift" \
  "$HERE/MomentExportPdf.swift" \
  "$HERE/MomentExportSharePreview.swift" \
  "$HERE/MomentBridgeExportProbe.swift" \
  "$HERE/MomentBridgeExportProbeFixture.swift" \
  "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentExportPdfDraw.swift" \
  "$HERE/MomentExportPdfDrawBlocks.swift" \
  "$HERE/MomentExportPdfDrawFlow.swift" \
  "$HERE/MomentExportPdfDrawMedia.swift" \
  "$HERE/MomentExportPdfDrawMd.swift" \
  "$HERE/MomentBridgeExportProbeBg.swift" \
  "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentBridgeExportProbeHeader.swift" \
  "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" \
  "$HERE/MomentSpotlight.swift" \
  "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" \
  "$HERE/MomentAtomKind.swift" \
  "$HERE/MomentDuoRail.swift" \
  "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" \
  "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorUI.swift" \
  "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" \
  "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentSimScenes.swift" \
  "$HERE/MomentSimKbScenes.swift" \
  "$HERE/MomentSimHomeGrid.swift" \
  "$HERE/MomentSimKbCornerScenes.swift" \
  "$HERE/MomentSimKbCornerDump.swift" \
  "$HERE/MomentSimSearchRotate.swift" \
  "$HERE/MomentSimAuditMd.swift" \
  "$HERE/MomentSimSlashSeq.swift" \
  "$HERE/MomentSimAuditPlain.swift" \
  "$HERE/MomentSimSettle.swift" \
  "$HERE/MomentSimNext.swift" \
  "$HERE/MomentSimExistingBlock.swift" \
  "$HERE/MomentSimCaretEnter.swift" \
  "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" \
  "$HERE/MomentSimKbAvoid.swift" \
  "$HERE/MomentSimKbEmptyTail.swift" \
  "$HERE/MomentSimWatchdog.swift" \
  "$HERE/MomentSimKbSlashInsert.swift" \
  "$HERE/MomentSimMixHeadBold.swift" \
  "$HERE/MomentSimLineXA.swift" \
  "$HERE/MomentSimLineXC1.swift" \
  "$HERE/MomentSimUndoBlocks.swift" \
  "$HERE/MomentSimLineXC2.swift" \
  "$HERE/MomentSimCaretJump.swift" \
  "$HERE/MomentSimBgColorHold.swift" \
  "$HERE/MomentSimBgPopFlush.swift" \
  "$HERE/MomentSimCalloutParity.swift" \
  "$HERE/MomentEmptyNote.swift" \
  "$HERE/MomentSimEmptyNote.swift" \
  "$HERE/MomentSimSelfVerify.swift" \
  "$HERE/MomentSimBridgeScenes.swift" \
  "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" \
  "$HERE/MomentHomeDerive.swift" \
  "$HERE/MomentHomeAvatar.swift" \
  "$HERE/MomentHomeScroll.swift" \
  "$HERE/MomentHomeListRows.swift" \
  "$HERE/MomentHomeGrid.swift" \
  "$HERE/MomentHomeGridEmpty.swift" \
  "$HERE/MomentHomeMultiSelect.swift" \
  "$HERE/MomentHomeMultiExportOptions.swift" \
  "$HERE/MomentMultiExportCore.swift" \
  "$HERE/MomentLibraryLoad.swift" \
  "$HERE/MomentLibraryDeletion.swift" \
  "$HERE/MomentLibraryPersist.swift" \
  "$HERE/MomentLibraryBackup.swift" \
  "$HERE/MomentLibraryMdImport.swift" \
  "$HERE/MomentLibraryLinks.swift" \
  "$HERE/MomentEditorBlockRow.swift" \
  "$HERE/MomentEditorHeader.swift" \
  "$HERE/MomentEditorHeaderCapsule.swift" \
  "$HERE/MomentEditorMenus.swift" \
  "$HERE/MomentEditorMdBar.swift" \
  "$HERE/MomentEditorModelMd.swift" \
  "$HERE/MomentEditorModelMdEnter.swift" \
  "$HERE/MomentScalarGrapheme.swift" \
  "$HERE/MomentEditorMdPreviewMap.swift" \
  "$HERE/MomentMdTextGroupView.swift" \
  "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" \
  "$HERE/MomentSimLineXB.swift" \
  "$HERE/MomentEditorModelMdHandoff.swift" \
  "$HERE/MomentEditorModelMixMap.swift" \
  "$HERE/MomentEditorModelHistory.swift" \
  "$HERE/MomentEditorModelHistorySlash.swift" \
  "$HERE/MomentEditorBg.swift" \
  "$HERE/MomentEditorModelBlocks.swift" \
  "$HERE/MomentEditorModelNav.swift" \
  "$HERE/MomentEditorModelSlash.swift" \
  "$HERE/MomentEditorModelSlashDetect.swift" \
  "$HERE/MomentEditorModelSlashCmds.swift" \
  "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentEditorModelDragExport.swift" \
  "$HERE/MomentBridgeScenariosRead.swift" \
  "$HERE/MomentBridgeScenariosOps.swift" \
  "$HERE/MomentBridgeScenariosWrite.swift" \
  "$HERE/MomentBridgeScenariosWriteDelete.swift" \
  "$HERE/MomentBridgeScenariosWriteRecycle.swift" \
  "$HERE/MomentBridgeScenariosWriteDrag.swift" \
  "$HERE/MomentBridgeScenariosSnapshot.swift" \
  "$HERE/MomentBridgeScenariosTools.swift" \
  "$HERE/MomentBridgeUITestEditor.swift" \
  "$HERE/MomentBridgeUITestHashtag.swift" \
  "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentBridgeUITestMath.swift" \
  "$HERE/MomentBridgeUITestBlocks.swift" \
  "$HERE/MomentBridgeUITestImage.swift" \
  "$HERE/MomentBridgeUITestHome.swift" \
  "$HERE/MomentBridgeUITestCover.swift" \
  "$HERE/MomentBridgeUITestSettings.swift" \
  "$HERE/MomentBridgeUITestChrome.swift" \
  "$HERE/MomentBridgeUITestMedia.swift" \
  "$HERE/MomentSettingsBackup.swift" \
  "$HERE/MomentBridgePluginPhase3.swift" \
  "$HERE/MomentUserGuide.swift" \
  "$HERE/MomentSettingsLanguage.swift" \
  "$HERE/MomentSettingsAdvanced.swift" \
  "$HERE/MomentBridgeUITestFixture.swift" \
  "$HERE/MomentBridgeUITestDriver.swift" \
  "$HERE/MomentBridgeUITestDriverRun.swift" \
  "$HERE/MomentBridgeScenariosEngine.swift" \
  "$HERE/MomentBridgeScenariosCleanup.swift" \
  "$HERE/MomentBridgeUITestGallery.swift" \
  "$HERE/MomentBridgeUITestProbes.swift" \
  "$HERE/MomentMediaPin.swift" \
  "$HERE/MomentMediaBg.swift" \
  "$HERE/MomentMediaGeneration.swift" \
  "$HERE/MomentMediaPrefetch.swift" \
  "$HERE/MomentMediaAvatar.swift" \
  "$HERE/MomentMediaThumbStore.swift" \
  "$HERE/MomentImageLoader.swift" \
  "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" \
  "$HERE/MomentBridgeWriteSupport.swift" \
  "$HERE/MomentBridgeEditorTools.swift" \
  "$HERE/MomentBridgeWriteTools.swift" \
  "$HERE/MomentBridgeCrypto.swift" \
  "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentBridgeBatch.swift" \
  "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" \
  "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" \
  "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" \
  "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" \
  "$HERE/MomentBridgeEvents.swift" \
  "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" \
  "$HERE/MomentBridgeSettingsTools.swift" \
  "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentAttachmentBlocks.swift" \
  "$HERE/MomentLibraryTypes.swift" \
  "$HERE/MomentLibrarySeed.swift" \
  "$HERE/MomentEditorViewPanels.swift" \
  "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" \
  "$HERE/MomentEditorViewContent.swift" \
  "$HERE/MomentEditorCaretFollow.swift" \
  "$HERE/MomentBridgeScenariosRestore.swift" \
  "$HERE/MomentBridgeUITestSlash.swift" \
  "$HERE/MomentBridgeUITestEnterSplit.swift" \
  "$HERE/MomentBridgeUITestMdDualState.swift" \
  "$HERE/MomentBridgeUITestMdDualStateCycles.swift" \
  "$HERE/MomentBridgeUITestMathSteps.swift" \
  "$HERE/MomentBridgeUITestSettingsRoutes.swift" \
  "$HERE/MomentBridgeUITestTapMatrix.swift" \
  "$HERE/MomentBridgeUITestCoverBucket.swift" \
  "$HERE/MomentEditorSeatNav.swift" \
  "$HERE/MomentEditorTransitionHost.swift" \
  "$HERE/MomentNavSwipeBack.swift" \
  "$HERE/MomentBridgeUITestBg.swift" \
  "$HERE/MomentBridgeUITestBgSheet.swift" \
  "$HERE/MomentBridgeUITestTitle.swift" \
  "$HERE/MomentMemoBackground.swift" \
  "$HERE/MomentBridgePairing.swift" \
  "$HERE/MomentBridgeUITestHomeActions.swift" \
  "$HERE/MomentBridgeUITestUndoTail.swift" \
  "$HERE/MomentEditorTextCoordinator.swift" \
  "$HERE/MomentMdSingleHost.swift" \
  "$HERE/MomentMdSingleHostPieces.swift" \
  "$HERE/MomentBridgeScenariosLang.swift" \
  "$HERE/MomentEditorBlockRowDrag.swift" \
  "$HERE/MomentBridgeOpsCommand.swift" \
  "$HERE/MomentSplash.swift" \
  "$HERE/MomentGestureHint.swift" \
  "$HERE/MomentDragTarget.swift" \
  "$HERE/MomentBridgeUITestDragCross.swift" \
  "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentEditorInline.swift" \
  "$HERE/MomentEditorInlineHighlight.swift" \
  "$HERE/MomentEditorRunMap.swift" \
  "$HERE/MomentEditorRunView.swift" \
  "$HERE/MomentEditorRunCoordinator.swift" \
  "$HERE/MomentEditorRunPaste.swift" \
  "$HERE/MomentEditorRunSpan.swift" \
  "$HERE/MomentEditorRunKeys.swift" \
  "$HERE/MomentEditorRunLayout.swift" \
  "$HERE/MomentEditorRunLayoutFill.swift" \
  "$HERE/MomentEditorRunSig.swift" \
  "$HERE/MomentEditorRunDecor.swift" \
  "$HERE/MomentEditorRunRow.swift" \
  "$HERE/MomentHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  -primary-file "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/home_grid_view.o"
# SZ216 拆分新文件 primary 遍（体量锁拆册入册）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" \
  "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" \
  "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" \
  "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" \
  "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" \
  "$HERE/MomentExportFiles.swift" \
  "$HERE/MomentExportStyles.swift" \
  "$HERE/MomentExportChrome.swift" \
  "$HERE/MomentExportInlines.swift" \
  "$HERE/MomentExportBlocks.swift" \
  "$HERE/MomentExportHtml.swift" \
  "$HERE/MomentExportMarkdown.swift" \
  "$HERE/MomentExportImageOptions.swift" \
  "$HERE/MomentExportPanel.swift" \
  "$HERE/MomentExportPdf.swift" \
  "$HERE/MomentExportSharePreview.swift" \
  "$HERE/MomentBridgeExportProbe.swift" \
  "$HERE/MomentBridgeExportProbeFixture.swift" \
  "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentExportPdfDraw.swift" \
  "$HERE/MomentExportPdfDrawBlocks.swift" \
  "$HERE/MomentExportPdfDrawFlow.swift" \
  "$HERE/MomentExportPdfDrawMedia.swift" \
  "$HERE/MomentExportPdfDrawMd.swift" \
  "$HERE/MomentBridgeExportProbeBg.swift" \
  "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentBridgeExportProbeHeader.swift" \
  "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" \
  "$HERE/MomentSpotlight.swift" \
  "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" \
  "$HERE/MomentAtomKind.swift" \
  "$HERE/MomentDuoRail.swift" \
  "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" \
  "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorUI.swift" \
  "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" \
  "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentSimScenes.swift" \
  "$HERE/MomentSimKbScenes.swift" \
  "$HERE/MomentSimHomeGrid.swift" \
  "$HERE/MomentSimKbCornerScenes.swift" \
  "$HERE/MomentSimKbCornerDump.swift" \
  "$HERE/MomentSimSearchRotate.swift" \
  "$HERE/MomentSimAuditMd.swift" \
  "$HERE/MomentSimSlashSeq.swift" \
  "$HERE/MomentSimAuditPlain.swift" \
  "$HERE/MomentSimSettle.swift" \
  "$HERE/MomentSimNext.swift" \
  "$HERE/MomentSimExistingBlock.swift" \
  "$HERE/MomentSimCaretEnter.swift" \
  "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" \
  "$HERE/MomentSimKbAvoid.swift" \
  "$HERE/MomentSimKbEmptyTail.swift" \
  "$HERE/MomentSimWatchdog.swift" \
  "$HERE/MomentSimKbSlashInsert.swift" \
  "$HERE/MomentSimMixHeadBold.swift" \
  "$HERE/MomentSimLineXA.swift" \
  "$HERE/MomentSimLineXC1.swift" \
  "$HERE/MomentSimUndoBlocks.swift" \
  "$HERE/MomentSimLineXC2.swift" \
  "$HERE/MomentSimCaretJump.swift" \
  "$HERE/MomentSimBgColorHold.swift" \
  "$HERE/MomentSimBgPopFlush.swift" \
  "$HERE/MomentSimCalloutParity.swift" \
  "$HERE/MomentEmptyNote.swift" \
  "$HERE/MomentSimEmptyNote.swift" \
  "$HERE/MomentSimSelfVerify.swift" \
  "$HERE/MomentSimBridgeScenes.swift" \
  "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" \
  "$HERE/MomentHomeDerive.swift" \
  "$HERE/MomentHomeAvatar.swift" \
  "$HERE/MomentHomeScroll.swift" \
  "$HERE/MomentHomeListRows.swift" \
  "$HERE/MomentHomeGrid.swift" \
  "$HERE/MomentHomeGridEmpty.swift" \
  "$HERE/MomentHomeMultiSelect.swift" \
  "$HERE/MomentHomeMultiExportOptions.swift" \
  "$HERE/MomentMultiExportCore.swift" \
  "$HERE/MomentLibraryLoad.swift" \
  "$HERE/MomentLibraryDeletion.swift" \
  "$HERE/MomentLibraryPersist.swift" \
  "$HERE/MomentLibraryBackup.swift" \
  "$HERE/MomentLibraryMdImport.swift" \
  "$HERE/MomentLibraryLinks.swift" \
  "$HERE/MomentEditorBlockRow.swift" \
  "$HERE/MomentEditorHeader.swift" \
  "$HERE/MomentEditorHeaderCapsule.swift" \
  "$HERE/MomentEditorMenus.swift" \
  "$HERE/MomentEditorMdBar.swift" \
  "$HERE/MomentEditorModelMd.swift" \
  "$HERE/MomentEditorModelMdEnter.swift" \
  "$HERE/MomentScalarGrapheme.swift" \
  "$HERE/MomentEditorMdPreviewMap.swift" \
  "$HERE/MomentMdTextGroupView.swift" \
  "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" \
  "$HERE/MomentSimLineXB.swift" \
  "$HERE/MomentEditorModelMdHandoff.swift" \
  "$HERE/MomentEditorModelMixMap.swift" \
  "$HERE/MomentEditorModelHistory.swift" \
  "$HERE/MomentEditorModelHistorySlash.swift" \
  "$HERE/MomentEditorBg.swift" \
  "$HERE/MomentEditorModelBlocks.swift" \
  "$HERE/MomentEditorModelNav.swift" \
  "$HERE/MomentEditorModelSlash.swift" \
  "$HERE/MomentEditorModelSlashDetect.swift" \
  "$HERE/MomentEditorModelSlashCmds.swift" \
  "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentEditorModelDragExport.swift" \
  "$HERE/MomentBridgeScenariosRead.swift" \
  "$HERE/MomentBridgeScenariosOps.swift" \
  "$HERE/MomentBridgeScenariosWrite.swift" \
  "$HERE/MomentBridgeScenariosWriteDelete.swift" \
  "$HERE/MomentBridgeScenariosWriteRecycle.swift" \
  "$HERE/MomentBridgeScenariosWriteDrag.swift" \
  "$HERE/MomentBridgeScenariosSnapshot.swift" \
  "$HERE/MomentBridgeScenariosTools.swift" \
  "$HERE/MomentBridgeUITestEditor.swift" \
  "$HERE/MomentBridgeUITestHashtag.swift" \
  "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentBridgeUITestMath.swift" \
  "$HERE/MomentBridgeUITestBlocks.swift" \
  "$HERE/MomentBridgeUITestImage.swift" \
  "$HERE/MomentBridgeUITestHome.swift" \
  "$HERE/MomentBridgeUITestCover.swift" \
  "$HERE/MomentBridgeUITestSettings.swift" \
  "$HERE/MomentBridgeUITestChrome.swift" \
  "$HERE/MomentBridgeUITestMedia.swift" \
  "$HERE/MomentSettingsBackup.swift" \
  "$HERE/MomentBridgePluginPhase3.swift" \
  "$HERE/MomentUserGuide.swift" \
  "$HERE/MomentSettingsLanguage.swift" \
  "$HERE/MomentSettingsAdvanced.swift" \
  "$HERE/MomentBridgeUITestFixture.swift" \
  "$HERE/MomentBridgeUITestDriver.swift" \
  "$HERE/MomentBridgeUITestDriverRun.swift" \
  "$HERE/MomentBridgeScenariosEngine.swift" \
  "$HERE/MomentBridgeScenariosCleanup.swift" \
  "$HERE/MomentBridgeUITestGallery.swift" \
  "$HERE/MomentBridgeUITestProbes.swift" \
  "$HERE/MomentMediaPin.swift" \
  "$HERE/MomentMediaBg.swift" \
  "$HERE/MomentMediaGeneration.swift" \
  "$HERE/MomentMediaPrefetch.swift" \
  "$HERE/MomentMediaAvatar.swift" \
  "$HERE/MomentMediaThumbStore.swift" \
  "$HERE/MomentImageLoader.swift" \
  "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" \
  "$HERE/MomentBridgeWriteSupport.swift" \
  "$HERE/MomentBridgeEditorTools.swift" \
  "$HERE/MomentBridgeWriteTools.swift" \
  "$HERE/MomentBridgeCrypto.swift" \
  "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentBridgeBatch.swift" \
  "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" \
  "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" \
  "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" \
  "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" \
  "$HERE/MomentBridgeEvents.swift" \
  "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" \
  "$HERE/MomentBridgeSettingsTools.swift" \
  "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentAttachmentBlocks.swift" \
  "$HERE/MomentLibraryTypes.swift" \
  "$HERE/MomentLibrarySeed.swift" \
  "$HERE/MomentEditorViewPanels.swift" \
  "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" \
  "$HERE/MomentEditorViewContent.swift" \
  "$HERE/MomentEditorCaretFollow.swift" \
  "$HERE/MomentBridgeScenariosRestore.swift" \
  "$HERE/MomentBridgeUITestSlash.swift" \
  "$HERE/MomentBridgeUITestEnterSplit.swift" \
  "$HERE/MomentBridgeUITestMdDualState.swift" \
  "$HERE/MomentBridgeUITestMdDualStateCycles.swift" \
  "$HERE/MomentBridgeUITestMathSteps.swift" \
  "$HERE/MomentBridgeUITestSettingsRoutes.swift" \
  "$HERE/MomentBridgeUITestTapMatrix.swift" \
  "$HERE/MomentBridgeUITestCoverBucket.swift" \
  "$HERE/MomentEditorSeatNav.swift" \
  "$HERE/MomentEditorTransitionHost.swift" \
  "$HERE/MomentNavSwipeBack.swift" \
  "$HERE/MomentBridgeUITestBg.swift" \
  "$HERE/MomentBridgeUITestBgSheet.swift" \
  "$HERE/MomentBridgeUITestTitle.swift" \
  "$HERE/MomentMemoBackground.swift" \
  "$HERE/MomentBridgePairing.swift" \
  "$HERE/MomentBridgeUITestHomeActions.swift" \
  "$HERE/MomentBridgeUITestUndoTail.swift" \
  "$HERE/MomentEditorTextCoordinator.swift" \
  "$HERE/MomentMdSingleHost.swift" \
  "$HERE/MomentMdSingleHostPieces.swift" \
  "$HERE/MomentBridgeScenariosLang.swift" \
  "$HERE/MomentEditorBlockRowDrag.swift" \
  "$HERE/MomentBridgeOpsCommand.swift" \
  "$HERE/MomentSplash.swift" \
  "$HERE/MomentGestureHint.swift" \
  "$HERE/MomentDragTarget.swift" \
  "$HERE/MomentBridgeUITestDragCross.swift" \
  "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentEditorInline.swift" \
  "$HERE/MomentEditorInlineHighlight.swift" \
  "$HERE/MomentEditorRunMap.swift" \
  "$HERE/MomentEditorRunView.swift" \
  "$HERE/MomentEditorRunCoordinator.swift" \
  "$HERE/MomentEditorRunPaste.swift" \
  "$HERE/MomentEditorRunSpan.swift" \
  "$HERE/MomentEditorRunKeys.swift" \
  "$HERE/MomentEditorRunLayout.swift" \
  "$HERE/MomentEditorRunLayoutFill.swift" \
  "$HERE/MomentEditorRunSig.swift" \
  "$HERE/MomentEditorRunDecor.swift" \
  "$HERE/MomentEditorRunRow.swift" \
  "$HERE/MomentHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  -primary-file "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/multiselect_store.o"
# SZ216 拆分新文件 primary 遍（体量锁拆册入册）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" \
  "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" \
  "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" \
  "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" \
  "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" \
  "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" \
  "$HERE/MomentExportFiles.swift" \
  "$HERE/MomentExportStyles.swift" \
  "$HERE/MomentExportChrome.swift" \
  "$HERE/MomentExportInlines.swift" \
  "$HERE/MomentExportBlocks.swift" \
  "$HERE/MomentExportHtml.swift" \
  "$HERE/MomentExportMarkdown.swift" \
  "$HERE/MomentExportImageOptions.swift" \
  "$HERE/MomentExportPanel.swift" \
  "$HERE/MomentExportPdf.swift" \
  "$HERE/MomentExportSharePreview.swift" \
  "$HERE/MomentBridgeExportProbe.swift" \
  "$HERE/MomentBridgeExportProbeFixture.swift" \
  "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentExportPdfDraw.swift" \
  "$HERE/MomentExportPdfDrawBlocks.swift" \
  "$HERE/MomentExportPdfDrawFlow.swift" \
  "$HERE/MomentExportPdfDrawMedia.swift" \
  "$HERE/MomentExportPdfDrawMd.swift" \
  "$HERE/MomentBridgeExportProbeBg.swift" \
  "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentBridgeExportProbePixel.swift" \
  "$HERE/MomentBridgeExportProbeHeader.swift" \
  "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" \
  "$HERE/MomentSpotlight.swift" \
  "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" \
  "$HERE/MomentAtomKind.swift" \
  "$HERE/MomentDuoRail.swift" \
  "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" \
  "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" \
  "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" \
  "$HERE/MomentEditorUI.swift" \
  "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" \
  "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" \
  "$HERE/MomentSimScenes.swift" \
  "$HERE/MomentSimKbScenes.swift" \
  "$HERE/MomentSimHomeGrid.swift" \
  "$HERE/MomentSimKbCornerScenes.swift" \
  "$HERE/MomentSimKbCornerDump.swift" \
  "$HERE/MomentSimSearchRotate.swift" \
  "$HERE/MomentSimAuditMd.swift" \
  "$HERE/MomentSimSlashSeq.swift" \
  "$HERE/MomentSimAuditPlain.swift" \
  "$HERE/MomentSimSettle.swift" \
  "$HERE/MomentSimNext.swift" \
  "$HERE/MomentSimExistingBlock.swift" \
  "$HERE/MomentSimCaretEnter.swift" \
  "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" \
  "$HERE/MomentSimKbAvoid.swift" \
  "$HERE/MomentSimKbEmptyTail.swift" \
  "$HERE/MomentSimWatchdog.swift" \
  "$HERE/MomentSimKbSlashInsert.swift" \
  "$HERE/MomentSimMixHeadBold.swift" \
  "$HERE/MomentSimLineXA.swift" \
  "$HERE/MomentSimLineXC1.swift" \
  "$HERE/MomentSimUndoBlocks.swift" \
  "$HERE/MomentSimLineXC2.swift" \
  "$HERE/MomentSimCaretJump.swift" \
  "$HERE/MomentSimBgColorHold.swift" \
  "$HERE/MomentSimBgPopFlush.swift" \
  "$HERE/MomentSimCalloutParity.swift" \
  "$HERE/MomentEmptyNote.swift" \
  "$HERE/MomentSimEmptyNote.swift" \
  "$HERE/MomentSimSelfVerify.swift" \
  "$HERE/MomentSimBridgeScenes.swift" \
  "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" \
  "$HERE/MomentHomeDerive.swift" \
  "$HERE/MomentHomeAvatar.swift" \
  "$HERE/MomentHomeScroll.swift" \
  "$HERE/MomentHomeListRows.swift" \
  "$HERE/MomentHomeGrid.swift" \
  "$HERE/MomentHomeGridEmpty.swift" \
  "$HERE/MomentHomeMultiSelect.swift" \
  "$HERE/MomentHomeMultiExportOptions.swift" \
  "$HERE/MomentMultiExportCore.swift" \
  "$HERE/MomentLibraryLoad.swift" \
  "$HERE/MomentLibraryDeletion.swift" \
  "$HERE/MomentLibraryPersist.swift" \
  "$HERE/MomentLibraryBackup.swift" \
  "$HERE/MomentLibraryMdImport.swift" \
  "$HERE/MomentLibraryLinks.swift" \
  "$HERE/MomentEditorBlockRow.swift" \
  "$HERE/MomentEditorHeader.swift" \
  "$HERE/MomentEditorHeaderCapsule.swift" \
  "$HERE/MomentEditorMenus.swift" \
  "$HERE/MomentEditorMdBar.swift" \
  "$HERE/MomentEditorModelMd.swift" \
  "$HERE/MomentEditorModelMdEnter.swift" \
  "$HERE/MomentScalarGrapheme.swift" \
  "$HERE/MomentEditorMdPreviewMap.swift" \
  "$HERE/MomentMdTextGroupView.swift" \
  "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" \
  "$HERE/MomentSimLineXB.swift" \
  "$HERE/MomentEditorModelMdHandoff.swift" \
  "$HERE/MomentEditorModelMixMap.swift" \
  "$HERE/MomentEditorModelHistory.swift" \
  "$HERE/MomentEditorModelHistorySlash.swift" \
  "$HERE/MomentEditorBg.swift" \
  "$HERE/MomentEditorModelBlocks.swift" \
  "$HERE/MomentEditorModelNav.swift" \
  "$HERE/MomentEditorModelSlash.swift" \
  "$HERE/MomentEditorModelSlashDetect.swift" \
  "$HERE/MomentEditorModelSlashCmds.swift" \
  "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentEditorModelDragExport.swift" \
  "$HERE/MomentBridgeScenariosRead.swift" \
  "$HERE/MomentBridgeScenariosOps.swift" \
  "$HERE/MomentBridgeScenariosWrite.swift" \
  "$HERE/MomentBridgeScenariosWriteDelete.swift" \
  "$HERE/MomentBridgeScenariosWriteRecycle.swift" \
  "$HERE/MomentBridgeScenariosWriteDrag.swift" \
  "$HERE/MomentBridgeScenariosSnapshot.swift" \
  "$HERE/MomentBridgeScenariosTools.swift" \
  "$HERE/MomentBridgeUITestEditor.swift" \
  "$HERE/MomentBridgeUITestHashtag.swift" \
  "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentBridgeUITestMath.swift" \
  "$HERE/MomentBridgeUITestBlocks.swift" \
  "$HERE/MomentBridgeUITestImage.swift" \
  "$HERE/MomentBridgeUITestHome.swift" \
  "$HERE/MomentBridgeUITestCover.swift" \
  "$HERE/MomentBridgeUITestSettings.swift" \
  "$HERE/MomentBridgeUITestChrome.swift" \
  "$HERE/MomentBridgeUITestMedia.swift" \
  "$HERE/MomentSettingsBackup.swift" \
  "$HERE/MomentBridgePluginPhase3.swift" \
  "$HERE/MomentUserGuide.swift" \
  "$HERE/MomentSettingsLanguage.swift" \
  "$HERE/MomentSettingsAdvanced.swift" \
  "$HERE/MomentBridgeUITestFixture.swift" \
  "$HERE/MomentBridgeUITestDriver.swift" \
  "$HERE/MomentBridgeUITestDriverRun.swift" \
  "$HERE/MomentBridgeScenariosEngine.swift" \
  "$HERE/MomentBridgeScenariosCleanup.swift" \
  "$HERE/MomentBridgeUITestGallery.swift" \
  "$HERE/MomentBridgeUITestProbes.swift" \
  "$HERE/MomentMediaPin.swift" \
  "$HERE/MomentMediaBg.swift" \
  "$HERE/MomentMediaGeneration.swift" \
  "$HERE/MomentMediaPrefetch.swift" \
  "$HERE/MomentMediaAvatar.swift" \
  "$HERE/MomentMediaThumbStore.swift" \
  "$HERE/MomentImageLoader.swift" \
  "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" \
  "$HERE/MomentBridgeWriteSupport.swift" \
  "$HERE/MomentBridgeEditorTools.swift" \
  "$HERE/MomentBridgeWriteTools.swift" \
  "$HERE/MomentBridgeCrypto.swift" \
  "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentBridgeBatch.swift" \
  "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" \
  "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" \
  "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" \
  "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" \
  "$HERE/MomentBridgeEvents.swift" \
  "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" \
  "$HERE/MomentBridgeSettingsTools.swift" \
  "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentAttachmentBlocks.swift" \
  "$HERE/MomentLibraryTypes.swift" \
  "$HERE/MomentLibrarySeed.swift" \
  "$HERE/MomentEditorViewPanels.swift" \
  "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" \
  "$HERE/MomentEditorViewContent.swift" \
  "$HERE/MomentEditorCaretFollow.swift" \
  "$HERE/MomentBridgeScenariosRestore.swift" \
  "$HERE/MomentBridgeUITestSlash.swift" \
  "$HERE/MomentBridgeUITestEnterSplit.swift" \
  "$HERE/MomentBridgeUITestMdDualState.swift" \
  "$HERE/MomentBridgeUITestMdDualStateCycles.swift" \
  "$HERE/MomentBridgeUITestMathSteps.swift" \
  "$HERE/MomentBridgeUITestSettingsRoutes.swift" \
  "$HERE/MomentBridgeUITestTapMatrix.swift" \
  "$HERE/MomentBridgeUITestCoverBucket.swift" \
  "$HERE/MomentEditorSeatNav.swift" \
  "$HERE/MomentEditorTransitionHost.swift" \
  "$HERE/MomentNavSwipeBack.swift" \
  "$HERE/MomentBridgeUITestBg.swift" \
  "$HERE/MomentBridgeUITestBgSheet.swift" \
  "$HERE/MomentBridgeUITestTitle.swift" \
  "$HERE/MomentMemoBackground.swift" \
  "$HERE/MomentBridgePairing.swift" \
  "$HERE/MomentBridgeUITestHomeActions.swift" \
  "$HERE/MomentBridgeUITestUndoTail.swift" \
  "$HERE/MomentEditorTextCoordinator.swift" \
  "$HERE/MomentMdSingleHost.swift" \
  "$HERE/MomentMdSingleHostPieces.swift" \
  "$HERE/MomentBridgeScenariosLang.swift" \
  "$HERE/MomentEditorBlockRowDrag.swift" \
  "$HERE/MomentBridgeOpsCommand.swift" \
  "$HERE/MomentSplash.swift" \
  "$HERE/MomentGestureHint.swift" \
  "$HERE/MomentDragTarget.swift" \
  "$HERE/MomentBridgeUITestDragCross.swift" \
  "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentEditorInline.swift" \
  "$HERE/MomentEditorInlineHighlight.swift" \
  "$HERE/MomentEditorRunMap.swift" \
  "$HERE/MomentEditorRunView.swift" \
  "$HERE/MomentEditorRunCoordinator.swift" \
  "$HERE/MomentEditorRunPaste.swift" \
  "$HERE/MomentEditorRunSpan.swift" \
  "$HERE/MomentEditorRunKeys.swift" \
  "$HERE/MomentEditorRunLayout.swift" \
  "$HERE/MomentEditorRunLayoutFill.swift" \
  "$HERE/MomentEditorRunSig.swift" \
  "$HERE/MomentEditorRunDecor.swift" \
  "$HERE/MomentEditorRunRow.swift" \
  "$HERE/MomentHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeGridSwipe.swift" \
  "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  -primary-file "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/note_ai.o"
# 汇合登记补遍（2026-12-31）：汇合/拆分新文件 primary 一遍（B16-1b 名单恒等）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/liveops_notify.o"
# 汇合登记补遍（2026-12-31）：汇合/拆分新文件 primary 一遍（B16-1b 名单恒等）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/theme_layout.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentLiveStyle.swift" "$HERE/MomentThemeLayout.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/live_style.o"
# 汇合登记补遍（2026-12-31）：汇合/拆分新文件 primary 一遍（B16-1b 名单恒等）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/theme_layout_detail.o"
# 汇合登记补遍（2026-12-31）：汇合/拆分新文件 primary 一遍（B16-1b 名单恒等）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_identity.o"
# 汇合登记补遍（2026-12-31）：汇合/拆分新文件 primary 一遍（B16-1b 名单恒等）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_plugin_data.o"
# 汇合登记补遍（2026-12-31）：汇合/拆分新文件 primary 一遍（B16-1b 名单恒等）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_plugin_detail_scope.o"
# 汇合登记补遍（2026-12-31）：汇合/拆分新文件 primary 一遍（B16-1b 名单恒等）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportPdfDrawList.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  $COMMON -o "$OUT/export_pdf_draw_list.o"
# 汇合登记补遍（2026-12-31）：图标包 primary 一遍（原误叠入 bridge_protocol 遍、无 .o 产出）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentIconPack.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/icon_pack.o"
