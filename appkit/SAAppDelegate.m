//
//  SAAppDelegate.m
//  spiritedarray
//
//  Created by Dave Horlick on 10/19/12.
//  Copyleft 2012 River Porpoise Software
//

#import "SAAppDelegate.h"
#import "SpiritedArray.h"
#import "SALayer.h"
#import "GifEncoder.h"

#import "SATileDrawingStrategy.h"
#import "SALightEmittingDiodeTileDrawingStrategy.h"
#import "SAFatBitsTileDrawingStrategy.h"
#import "SAInverseFatBitsTileDrawingStrategy.h"
#import "SAGraphPaperTileDrawingStrategy.h"
#import "SAH264AvEncoder.h"
#import "SAMacroblockedBounded.h"
#import "SAConcreteBounded.h"
@implementation SAAppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    inaugural = YES;
}

-(IBAction) doOpenFile:(id)sender
{
    NSOpenPanel* openDlg = [NSOpenPanel openPanel];
    [openDlg setCanChooseFiles:YES];
    [openDlg setAllowsMultipleSelection:NO];
	[openDlg setAllowedFileTypes:[NSImage imageTypes]];
    
    [openDlg beginSheetModalForWindow: _window completionHandler: ^(NSInteger returnCode)
        {
		    if (returnCode == NSModalResponseOK)
            {
                NSURL* toOpen = [openDlg URL];
                NSString* fileName = [toOpen path];
                
                // NSLog(@"got file %@", fileName);
                
				[self->_view setPostsBoundsChangedNotifications: YES];
                
                NSString* fileExtension = [fileName pathExtension];
                
                if ([fileExtension isCaseInsensitiveLike:@"gif"] || [fileExtension isCaseInsensitiveLike:@"png"])
                {
                    SATileDrawingStrategy* oldTileDrawingStrategy = nil;
                    if (self.viewHelper!=nil)
                        oldTileDrawingStrategy = [self.viewHelper tileDrawingStrategy];
                    
                    // This reads the whole file. If that fails, whatever is already open stays that way.
                    SAViewHelper* openedViewHelper = nil;

                    @try
                    {
                        openedViewHelper = [[SAViewHelper alloc] initWith:self->_view Path: fileName];
                    }
                    @catch (NSException* exception)
                    {
                        NSLog(@"Couldn't open %@: %@", fileName, exception);

                        // The open panel's sheet has to be out of the way before another can be presented.
                        [openDlg orderOut:nil];
                        [self showOpenFailureOfFile:[fileName lastPathComponent] Reason:[exception reason]];
                        return;
                    }

					self.viewHelper = openedViewHelper;
					if (self->inaugural)
                    {
                        [self doGraphPaper:nil];
						self->inaugural = NO;
                    }
                    else
                        [self.viewHelper setTileDrawingStrategy:oldTileDrawingStrategy];
                    
                    SALayer* layer = [[SALayer alloc] initWithViewHelper:self.viewHelper];
					self->_view.layer = layer;
                    
					layer.bounds = [self->_view bounds];
                    layer.timeValue = 0;
					// NSLog(@"layer.position: %f, %f", layer.position.x, layer.position.y);
                    layer.delegate = self.viewHelper;
                    
                    CAMediaTimingFunction *timingfn = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear];
                    
                    CABasicAnimation *anim = [CABasicAnimation animationWithKeyPath:@"timeValue"];
                    anim.fromValue = 0;
                    // NSLog(@"Mark! [self.viewHelper frames]=%u", [self.viewHelper frames]);
                    anim.toValue = [NSNumber numberWithDouble:(double)[self.viewHelper frames]-0.01];
                    anim.timingFunction = timingfn;
                    
                    uint average = [[self.viewHelper content] averagePlaybackDelayInCentisBetweenFrames];
                    // NSLog(@"average delay between frames in centis = %u", average);
                    
                    anim.duration = average * (double)[self.viewHelper frames] / 100.0;
                    // NSLog(@"anim.duration = %f", anim.duration);
                    anim.repeatCount = INFINITY;
                    anim.fillMode = kCAFillModeForwards;
                    anim.removedOnCompletion = NO;
                
                    // TODO figure out how to get this from repeating integer timeValues
                    
                    [CATransaction begin];
                    [layer addAnimation:anim forKey:@"timeValue"];
					[self->_view setWantsLayer:YES];
                    [CATransaction commit];
                    
					[self->_exportAsGif setEnabled:YES];
					[self->_exportAsH264EncodedMp4Video setEnabled:YES];
					[self->_exportAsH264EncodedQuickTimeMovie setEnabled:YES];
                    
					[self->_lightEmittingDiodes setEnabled:YES];
					[self->_fatBits setEnabled:YES];
					[self->_inverseFatBits setEnabled:YES];
					[self->_solidColors setEnabled:YES];
					[self->_meta setEnabled: YES];
					[self->_graphPaper setEnabled:YES];
					
                    [self.tileWidthSlider setHidden:NO];
                    [self.tileHeightSlider setHidden:NO];
                    [self.lockIcon setHidden:NO];
                    [self showLockIconLocked:YES]; // A newly opened file starts with the sliders locked together.
					
					[SAAppDelegate uncheckAllBut:_radius0 In:self->_blur];
                    
                    NSString* title = [[toOpen pathComponents] lastObject];
                    
                    if (title!=nil)
                        [[self.view window] setTitle:title]; // TODO concatenate with MIDI if loaded?
                }
                /* else if ([fileExtension isCaseInsensitiveLike:@"mid"]
                         || [fileExtension isCaseInsensitiveLike:@"midi"])
                {
                    CFURLRef midiFileURL = CFURLCreateFromFileSystemRepresentation(kCFAllocatorDefault, (const UInt8*)[fileName UTF8String], [fileName length]+1, false); // Why is +1 necessary here?
                    
                    MusicPlayer musicPlayer;
                    NewMusicPlayer(&musicPlayer);
                    
                    OSStatus result = noErr;
                    
                    MusicSequence musicSequence;
                    
                    result = NewMusicSequence(&musicSequence);
                    
                    if (result!=noErr)
                    {
                        [NSException raise:@"play" format:@"Can't create MusicSequence. Error code %d", (int)result];
                    }
                    
                    CFErrorRef thisErr;
                    if (!CFURLResourceIsReachable(midiFileURL, &thisErr))
                    {
                        CFStringRef pErrDesc = CFErrorCopyDescription( thisErr );
                        
                        if( pErrDesc != NULL )
                        {
                            [NSException raise:@"Can't resolve URL" format:@">> %@", pErrDesc];
                        }
                    }
                    
                    result = MusicSequenceFileLoad(musicSequence, midiFileURL, 0, 0);
                    
                    if (result!=noErr)
                    {
                        [NSException raise:@"play" format:@"Can't load MusicSequence. Error code %d", (int)result];
                    }
                    
                    MusicPlayerSetSequence(musicPlayer, musicSequence);
                    MusicPlayerPreroll(musicPlayer);
                    MusicPlayerStart(musicPlayer);
                } */
                else
                {
                    NSAlert *alert = [[NSAlert alloc] init];
                    [alert addButtonWithTitle:@"OK"];
                    [alert setMessageText:@"Unrecognized File type"];
                    [alert setInformativeText:@"Sorry, but you can only open GIF and PNG files."];
					[alert setAlertStyle:NSAlertStyleWarning];
                    
					[alert beginSheetModalForWindow:self->_window modalDelegate:self didEndSelector:@selector(alertDidEnd:returnCode:contextInfo:) contextInfo:nil];
                }
            }
        }
     ];
}

-(void)showOpenFailureOfFile:(NSString*)fileName Reason:(NSString*)reason
{
    NSAlert *alert = [[NSAlert alloc] init];
    [alert addButtonWithTitle:@"OK"];
    [alert setMessageText:[NSString stringWithFormat:@"Couldn't Open “%@”", fileName]];
    [alert setInformativeText:[NSString stringWithFormat:@"Sorry, this file couldn't be read. It may be damaged. %@",
                               reason!=nil ? reason : @""]];
    [alert setAlertStyle:NSAlertStyleWarning];

    [alert beginSheetModalForWindow:_window completionHandler:nil];
}

- (void)alertDidEnd:(NSAlert *)alert returnCode:(NSInteger)returnCode
        contextInfo:(void *)contextInfo
{
}

-(IBAction) doExportAsGif:(id)sender
{
    NSSavePanel* saveDialog = [NSSavePanel savePanel];
    [saveDialog setAllowedFileTypes: [[NSArray alloc] initWithObjects:@"gif", nil]];
    
    [saveDialog setAccessoryView: self.exportSettingsView];
    [self setupVideoExportSettingsView];
    
    [saveDialog beginSheetModalForWindow: _window completionHandler: ^(NSInteger returnCode)
    {
		if (returnCode == NSModalResponseOK)
        {
            NSURL* fileUrl = [saveDialog URL];
            NSString* fileName = [fileUrl path];
            
            // NSLog(@"got file %@", fileName);
            
            SALayer* layer = (SALayer*)(self->_view.layer);
            
            GifEncoder* encoder = [GifEncoder new];
            if (![encoder encodeViewHelper:[self makeExportViewHelperWithPresetBlockSize:1U TrimmedBlockSize:1U] BlurRadius:layer.blurRadius FilePath:fileName])
            {
                NSAlert *alert = [[NSAlert alloc] init];
                [alert addButtonWithTitle:@"OK"];
                [alert setMessageText:@"GIF Export Failed"];
                [alert setInformativeText:@"Sorry, the GIF file couldn't be written."];
				[alert setAlertStyle:NSAlertStyleWarning];
				
                [alert beginSheetModalForWindow:self->_window modalDelegate:self didEndSelector:@selector(alertDidEnd:returnCode:contextInfo:) contextInfo:nil];
            }
        }
    }];
}


-(IBAction) doSolidColors:(id)sender
{
    if (self.viewHelper != nil)
    {
        [self.viewHelper setTileDrawingStrategy: [SATileDrawingStrategy new]];
        [SAAppDelegate uncheckAllBut:_solidColors In:_tiling];
    }
}

-(IBAction) doLightEmittingDiodes:(id)sender
{
    if (self.viewHelper != nil)
    {
        [self.viewHelper setTileDrawingStrategy: [SALightEmittingDiodeTileDrawingStrategy new]];
        [SAAppDelegate uncheckAllBut:_lightEmittingDiodes In:_tiling];
    }
}

-(IBAction) doFatBits:(id)sender
{
    if (self.viewHelper != nil)
    {
        [self.viewHelper setTileDrawingStrategy: [SAFatBitsTileDrawingStrategy new]];
        [SAAppDelegate uncheckAllBut:_fatBits In:_tiling];
    }
}

-(IBAction) doInverseFatBits:(id)sender
{
    if (self.viewHelper != nil)
    {
        [self.viewHelper setTileDrawingStrategy: [SAInverseFatBitsTileDrawingStrategy new]];
        [SAAppDelegate uncheckAllBut:_inverseFatBits In:_tiling];
    }
}

- (IBAction)doGraphPaper:(id)sender
{
    if (self.viewHelper!=nil)
    {
        [self.viewHelper setTileDrawingStrategy: [SAGraphPaperTileDrawingStrategy new]];
        [SAAppDelegate uncheckAllBut:_graphPaper In:_tiling];
    }
}

-(void) setMenu:(NSMenu*)menu ItemsEnabled:(BOOL) enabled
{
    NSArray* menuItems = [menu itemArray];
    
    for (uint i=0U; i<[menuItems count]; i++)
    {
        NSMenuItem* menuItem = [menuItems objectAtIndex:i];
        [menuItem setEnabled:enabled];
    }
}

+(void) uncheckAllBut:(NSMenuItem*)selection In:(NSMenu*)menu
{
    NSArray* menuItems = [menu itemArray];
    
    for (uint i=0U; i<[menuItems count]; i++)
    {
        NSMenuItem* menuItem = [menuItems objectAtIndex:i];
        if (menuItem==selection)
			[menuItem setState:NSControlStateValueOn];
        else
			[menuItem setState:NSControlStateValueOff];
        
        if ([menuItem hasSubmenu])
        {
            [SAAppDelegate uncheckAllBut:selection In:[menuItem submenu]];
        }
    }
}

+(void) uncheckAllButName:(NSString*)name In:(NSMenu*)menu
{
    NSArray* menuItems = [menu itemArray];
    
    for (uint i=0U; i<[menuItems count]; i++)
    {
        NSMenuItem* menuItem = [menuItems objectAtIndex:i];
        if ([[menuItem title] isEqual: name])
			[menuItem setState:NSControlStateValueOn];
        else
			[menuItem setState:NSControlStateValueOff];

        if ([menuItem hasSubmenu])
        {
            [SAAppDelegate uncheckAllButName:name In:[menuItem submenu]];
        }
    }
}

-(void)setupVideoExportSettingsView
{
    SAMacroblockedBounded* macroblocked = [[SAMacroblockedBounded alloc] initWithBounded:self.view AndMacroblockOfWidth:8U AndHeight:8U];
    
    self.videoExportSettingsController.initialWidthInPixels = macroblocked.bounds.size.width;
    self.videoExportSettingsController.initialHeightInPixels = macroblocked.bounds.size.height;
    
    // Hold on to what's on screen now, so a trimmed export matches the dimensions shown, even if the window changes.
    trimmedContent = [self.viewHelper obtainSpiritedArray];
    trimmedTileWidth = self.viewHelper.desiredTileWidth;
    trimmedTileHeight = self.viewHelper.desiredTileHeight;
    self.videoExportSettingsController.trimmedWidthInPixels = [trimmedContent width] * trimmedTileWidth;
    self.videoExportSettingsController.trimmedHeightInPixels = [trimmedContent height] * trimmedTileHeight;
    
    [self.videoExportSettingsController selectDefaultDimensions];
}

/**
 * Creates a view helper that renders at the dimensions chosen in the export settings view.
 * Dimensions are rounded up to a multiple of the block size.
 */
-(SAViewHelper*)makeExportViewHelperWithPresetBlockSize:(uint)presetBlockSize TrimmedBlockSize:(uint)trimmedBlockSize
{
    BOOL trimmed = [self.videoExportSettingsController usesTrimmedFraming];
    uint blockSize = trimmed ? trimmedBlockSize : presetBlockSize;
    
    NSRect rect = NSMakeRect(0, 0,
        [self.videoExportSettingsController.videoExportSettings.widthInPixels unsignedIntValue],
        [self.videoExportSettingsController.videoExportSettings.heightInPixels unsignedIntValue]);
    
    SAMacroblockedBounded* bounded = [[SAMacroblockedBounded alloc] initWithBounded:[[SAConcreteBounded alloc] initWith:rect]
                                                               AndMacroblockOfWidth:blockSize AndHeight:blockSize];
    
    // The on-screen preview keeps drawing during a video export, so the export can't share its tiling style.
    SATileDrawingStrategy* exportTileDrawingStrategy = [[self.viewHelper tileDrawingStrategy] copy];
    
    SAViewHelper* exportViewHelper;
    
    if (trimmed)
    {
        // No resampling or tile resizing: the picture has to be exactly what was measured.
        exportViewHelper = [[SAViewHelper alloc] initWith:bounded Content:trimmedContent
                                                TileWidth:trimmedTileWidth TileHeight:trimmedTileHeight];
        [exportViewHelper setTileDrawingStrategy:exportTileDrawingStrategy];
    }
    else
    {
        float tileFootprintCorrectionFactor = [self leastUpheavalTileFootprintCorrectionFactor];
        
        exportViewHelper = [[SAViewHelper alloc] initWith:bounded Path:[self.viewHelper spiritedArraySourceFilePath]];
        [exportViewHelper setTileDrawingStrategy:exportTileDrawingStrategy];
        
        // Otherwise, setting one tile dimension would overwrite the other.
        exportViewHelper.resizeTileWidthAndHeightTogether = NO;
        // A very small export could otherwise shrink a tile to nothing, and the resampler divides by the tile size.
        exportViewHelper.desiredTileWidth = MAX(1.0f, tileFootprintCorrectionFactor*self.viewHelper.desiredTileWidth);
        exportViewHelper.desiredTileHeight = MAX(1.0f, tileFootprintCorrectionFactor*self.viewHelper.desiredTileHeight);
    }
    
    return exportViewHelper;
}

-(void)showVideoExportFailure:(NSError*)error
{
    NSAlert *alert = [[NSAlert alloc] init];
    [alert addButtonWithTitle:@"OK"];
    [alert setMessageText:@"Video Export Failed"];
    
    NSString* informativeText = [NSString stringWithFormat:@"Sorry, the video file couldn't be written. %@", [error localizedDescription]];
    if ([error localizedFailureReason]!=nil)
        informativeText = [informativeText stringByAppendingFormat:@" %@", [error localizedFailureReason]];
    [alert setInformativeText:informativeText];
    [alert setAlertStyle:NSAlertStyleWarning];
    
    [alert beginSheetModalForWindow:_window completionHandler:nil];
}

-(void)exportVideoToUrl:(NSURL*)url QuicktimeContainer:(BOOL)quicktimeContainer BlurRadius:(uint)blurRadius SavePanel:(NSSavePanel*)savePanel
{
    // H.264 video needs even dimensions. Other than when trimming, round to whole 8-pixel blocks.
    SAViewHelper* exportViewHelper = [self makeExportViewHelperWithPresetBlockSize:8U TrimmedBlockSize:2U];
    
    NSTextField* label = [NSTextField labelWithString:[NSString stringWithFormat:@"Exporting “%@”…", [url lastPathComponent]]];
    label.frame = NSMakeRect(20, 52, 360, 18);
    label.lineBreakMode = NSLineBreakByTruncatingMiddle;
    
    NSProgressIndicator* progressIndicator = [[NSProgressIndicator alloc] initWithFrame:NSMakeRect(20, 22, 360, 20)];
    progressIndicator.indeterminate = NO;
    progressIndicator.minValue = 0.0;
    progressIndicator.maxValue = 1.0;
    
    NSPanel* progressPanel = [[NSPanel alloc] initWithContentRect:NSMakeRect(0, 0, 400, 90)
                                                        styleMask:NSWindowStyleMaskTitled
                                                          backing:NSBackingStoreBuffered
                                                            defer:NO];
    progressPanel.releasedWhenClosed = NO;
    [progressPanel.contentView addSubview:label];
    [progressPanel.contentView addSubview:progressIndicator];
    
    // The save panel's sheet has to be out of the way before another can be presented.
    [savePanel orderOut:nil];
    [_window beginSheet:progressPanel completionHandler:nil];
    
    SAH264AvEncoder* encoder = [SAH264AvEncoder new];
    [encoder encodeViewHelper:exportViewHelper BlurRadius:blurRadius Url:url QuicktimeContainer:quicktimeContainer
        ProgressHandler:^(double fraction)
        {
            progressIndicator.doubleValue = fraction;
            
            if (fraction>=1.0)
            {
                // The file still needs to be finished off, which can't be measured.
                label.stringValue = [NSString stringWithFormat:@"Finishing “%@”…", [url lastPathComponent]];
                progressIndicator.indeterminate = YES;
                [progressIndicator startAnimation:nil];
            }
        }
        CompletionHandler:^(NSError* error)
        {
            [self->_window endSheet:progressPanel];
            
            if (error!=nil)
                [self showVideoExportFailure:error];
        }];
}

-(IBAction)doExportAsH264EncodedMp4Video:(id)sender
{
    NSSavePanel* panel = [NSSavePanel savePanel];
    [panel setAllowedFileTypes: [[NSArray alloc] initWithObjects:@"mp4", nil]];
    
    [panel setAccessoryView: self.exportSettingsView];
    [self setupVideoExportSettingsView];
    
    [panel beginSheetModalForWindow: _window completionHandler: ^(NSInteger returnCode)
     {
		 if (returnCode == NSModalResponseOK)
         {
			 SALayer* layer = (SALayer*)(self->_view.layer);
             
             [self exportVideoToUrl:[panel URL] QuicktimeContainer:NO BlurRadius:layer.blurRadius SavePanel:panel];
         }
     }
     ];
}

-(IBAction)doExportAsH264EncodedQuickTimeMovie:(id)sender
{
    NSSavePanel *panel = [NSSavePanel savePanel];
    [panel setAllowedFileTypes: [[NSArray alloc] initWithObjects:@"mov", nil]];
    [panel setAccessoryView: self.exportSettingsView];

    [self setupVideoExportSettingsView];
    [panel setAccessoryView: self.exportSettingsView];
    
    [panel beginSheetModalForWindow: _window completionHandler: ^(NSInteger returnCode)
     {
		 if (returnCode == NSModalResponseOK)
         {
			 SALayer* layer = (SALayer*)(self->_view.layer);
             
             [self exportVideoToUrl:[panel URL] QuicktimeContainer:YES BlurRadius:layer.blurRadius SavePanel:panel];
         }
     }
     ];
}

-(void)handleBlurChoice:(uint)blurRadius MenuItem:(NSMenuItem*)menuItem
{
	SALayer* layer = (SALayer*)(self->_view.layer);
	layer.blurRadius = blurRadius;
	[SAAppDelegate uncheckAllBut:menuItem In:_blur];
	[layer updateBlurLayer];
}

-(IBAction)doBlurRadius0:(id)sender
{
	[self handleBlurChoice:0u MenuItem:_radius0];
}

-(IBAction)doBlurRadius1:(id)sender
{
	[self handleBlurChoice:1u MenuItem:_radius1];
}

-(IBAction)doBlurRadius2:(id)sender
{
	[self handleBlurChoice:2u MenuItem:_radius2];
}

-(IBAction)doBlurRadius3:(id)sender
{
	[self handleBlurChoice:3u MenuItem:_radius3];
}

-(IBAction)doBlurRadius4:(id)sender
{
	[self handleBlurChoice:4u MenuItem:_radius4];
}

-(IBAction)doBlurRadius5:(id)sender
{
	[self handleBlurChoice:5u MenuItem:_radius5];
}

-(IBAction)doBlurRadius6:(id)sender
{
	[self handleBlurChoice:6u MenuItem:_radius6];
}

-(IBAction)doBlurRadius7:(id)sender
{
	[self handleBlurChoice:7u MenuItem:_radius7];
}

-(IBAction)doBlurRadius8:(id)sender
{
	[self handleBlurChoice:8u MenuItem:_radius8];
}

-(IBAction)doBlurRadius9:(id)sender
{
	[self handleBlurChoice:9u MenuItem:_radius9];
}

-(IBAction)doBlurRadius10:(id)sender
{
	[self handleBlurChoice:10u MenuItem:_radius10];
}

-(IBAction)centerWindow:(id)sender
{
	[[self.view window] center];
}

-(float) leastUpheavalTileFootprintCorrectionFactor
{
    float a = [self.videoExportSettingsController.videoExportSettings.widthInPixels floatValue] / (float)self.videoExportSettingsController.initialWidthInPixels;
    float b = [self.videoExportSettingsController.videoExportSettings.heightInPixels floatValue] / (float)self.videoExportSettingsController.initialHeightInPixels;
    
    float c;
    
    if (a>1 && b>1)
    {
        if (a>b)
            c = b;
        else
            c = a;
    }
    else if (a<1 && b<1)
    {
        if (a>b)
            c = a;
        else
            c = b;
    }
    else
    {
        c = 1.0f;
    }
    
    // NSLog(@"tileFootprintCorrectionFactor=%f", c);
    
    return c;
}

- (IBAction)toggleResizeTileWidthAndHeightTogether:(id)sender
{
    if (!self.viewHelper.resizeTileWidthAndHeightTogether)
    {
        [self showLockIconLocked:YES];
        self.viewHelper.resizeTileWidthAndHeightTogether = true;
    }
    else
    {
        [self showLockIconLocked:NO];
        self.viewHelper.resizeTileWidthAndHeightTogether = false;
    }
}

/**
 * Draws the padlock as a system symbol, which is a single color and shows clearly whether the shackle is closed.
 * The emoji in the XIB is replaced.
 */
-(void) showLockIconLocked:(BOOL)locked
{
    NSString* symbolName = locked ? @"lock.fill" : @"lock.open.fill";
    NSString* description = locked ? @"Tile width and height locked together" : @"Tile width and height unlocked";

    [self.lockIcon setTitle:@""];
    [self.lockIcon setImage:[NSImage imageWithSystemSymbolName:symbolName accessibilityDescription:description]];
    [self.lockIcon setImagePosition:NSImageOnly];
}

@end
