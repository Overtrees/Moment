# build-app2 分段 07-editor-lib：块视图/设置/库/首页派生族（编排入口 build-app2.sh
# 按序 source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）。
# 块视图余族拆分文件（refactor_godfile_split
# B9 立）：primary 一遍。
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
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBlockViews.swift" \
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
  $COMMON -o "$OUT/blockviews.o"
# 块视图拆分文件（refactor_godfile_round2 分道E二次拆分）：primary 一遍。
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
  -primary-file "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/card_blockview.o"
# 块视图拆分文件（refactor_godfile_round2 分道E二次拆分）：primary 一遍。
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
  -primary-file "$HERE/MomentAttachmentBlocks.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/attachment_blocks.o"
# 编辑器文本族拆分文件（refactor_godfile_split
# B10 立）：primary 一遍。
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
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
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
  $COMMON -o "$OUT/editortext.o"
# 编辑器文本视图子类（fix_editor_body_tap_focus 体量拆分）：primary 一遍。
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
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorText.swift" "$HERE/MomentEditorHashtag.swift" \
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
  $COMMON -o "$OUT/editortextview.o"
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
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorTextView.swift"  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorHashtag.swift" \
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
  $COMMON -o "$OUT/editor_textview_tap.o"
# 正文行内标签胶囊（HT236）：primary 一遍。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" \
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
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" -primary-file "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editorhashtag.o"
# 编辑器文本拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentEditorTextCoordinator.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editortext_coordinator.o"

# 文本层原生化重构新文件 primary 遍（MomentEditorInline.swift）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_inline.o"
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorInline.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_inline_highlight.o"

# 文本层原生化重构新文件 primary 遍（MomentEditorRunMap.swift）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorRunMap.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runmap.o"

# 文本层原生化重构新文件 primary 遍（MomentEditorRunView.swift）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorRunView.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runview.o"

# 文本层原生化重构新文件 primary 遍（MomentEditorRunCoordinator.swift）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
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
  -primary-file "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runcoord.o"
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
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
  "$HERE/MomentEditorRunCoordinator.swift" -primary-file "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runpaste.o"
# [216] 拆分新文件 primary 遍（MomentEditorRunSpan.swift，跨段替换面自 RunCoordinator 迁出）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runspan.o"

# 文本层原生化重构新文件 primary 遍（MomentEditorRunKeys.swift）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorRunKeys.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runkeys.o"

# 文本层原生化重构新文件 primary 遍（MomentEditorRunLayout.swift）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runlayout.o"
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunSig.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runlayoutfill.o"
# MomentEditorRunSig.swift（线X路C1 入册）：primary 一遍。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runsig.o"


# 文本层原生化重构新文件 primary 遍（MomentEditorRunDecor.swift）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorRunDecor.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_rundecor.o"

# 文本层原生化重构新文件 primary 遍（MomentEditorRunRow.swift）。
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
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
  -primary-file "$HERE/MomentEditorRunRow.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_runrow.o"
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
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentSettings.swift" \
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
  $COMMON -o "$OUT/settings.o"
# 设置族拆分文件（refactor_godfile_round2 设置+写景道）：primary 一遍。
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
  -primary-file "$HERE/MomentSettingsBackup.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/settings_backup.o"
# 设置族拆分文件（refactor_godfile_round2 设置+写景道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePluginPhase3.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/settings_weather.o"
# 设置族拆分文件（refactor_godfile_round2 设置+写景道）：primary 一遍。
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
  -primary-file "$HERE/MomentUserGuide.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/settings_gestures.o"
# 设置族拆分文件（refactor_godfile_round2 设置+写景道）：primary 一遍。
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
  -primary-file "$HERE/MomentSettingsLanguage.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/settings_language.o"
# 设置高级页（P-07 运维面收纳）：primary 一遍。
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
  -primary-file "$HERE/MomentSettingsAdvanced.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/settings_advanced.o"
# 数据层拆分文件（refactor_godfile_split
# B12 立）：primary 一遍。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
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
  $COMMON -o "$OUT/library.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentLibraryWatchdog.swift" "$HERE/MomentLibrary.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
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
  $COMMON -o "$OUT/librarywatchdog.o"
# 库拆分文件（refactor_godfile_round2 分道E二次拆分）：primary 一遍。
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
  -primary-file "$HERE/MomentLibraryTypes.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/library_types.o"
# 库拆分文件（refactor_godfile_round2 分道E二次拆分）：primary 一遍。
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
  -primary-file "$HERE/MomentLibrarySeed.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/library_seed.o"
# 落盘态账本拆分文件（fix_persist_premutation_leak）：primary 一遍。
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
  -primary-file "$HERE/MomentLibraryLoad.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/library_load.o"
# 落盘态账本拆分文件（fix_persist_premutation_leak）：primary 一遍。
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
  -primary-file "$HERE/MomentLibraryDeletion.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/library_deletion.o"
# 落盘态账本拆分文件（fix_persist_premutation_leak）：primary 一遍。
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
  -primary-file "$HERE/MomentLibraryPersist.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/library_persist.o"
# 落盘态账本拆分文件（fix_persist_premutation_leak）：primary 一遍。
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
  -primary-file "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/library_backup.o"
# MD 资产包导入拆分文件（线 AM）：primary 一遍。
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
  -primary-file "$HERE/MomentLibraryMdImport.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
  "$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimSubpageAudit.swift" "$HERE/MomentSimHomeListSwipe.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
  "$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" \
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
  $COMMON -o "$OUT/library_mdimport.o"

# 落盘态账本拆分文件（fix_persist_premutation_leak）：primary 一遍。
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
  -primary-file "$HERE/MomentLibraryLinks.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/library_links.o"
# 首页族拆分文件（refactor_godfile_round2 首页道）：primary 一遍。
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
  -primary-file "$HERE/MomentHomeDerive.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/home_derive.o"
# 首页族拆分文件（refactor_godfile_round2 首页道）：primary 一遍。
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
  -primary-file "$HERE/MomentHomeAvatar.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/home_avatar.o"
# 首页族拆分文件（refactor_godfile_round2 首页道）：primary 一遍。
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
  -primary-file "$HERE/MomentHomeScroll.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/home_scroll.o"
# 首页族拆分文件（refactor_godfile_round2 首页道）：primary 一遍。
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
  -primary-file "$HERE/MomentHomeListRows.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/home_listrows.o"
# 首页族拆分文件（refactor_godfile_round2 首页道）：primary 一遍。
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
  -primary-file "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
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
  $COMMON -o "$OUT/home_grid.o"
# 首页宽屏网格空态（SZ216 体量拆分 自 MomentHomeGrid 迁出）：primary 一遍。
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
  -primary-file "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentHomeGrid.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" \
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
  $COMMON -o "$OUT/home_grid_empty.o"

# 首页多选（impl_list_multiselect）：primary 一遍。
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
  -primary-file "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/home_multiselect.o"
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
  "$HERE/MomentHomeMultiSelect.swift" -primary-file "$HERE/MomentHomeMultiExportOptions.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/home_multi_export_options.o"
# 多选导出纯核心（impl_list_multiselect）：primary 一遍。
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
  -primary-file "$HERE/MomentMultiExportCore.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/multi_export_core.o"
