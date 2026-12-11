program OopSendProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
type
	TProbeScript = string[255];
var
	senderScript, lockedTargetScript, openTargetScript, thirdTargetScript: TProbeScript;
	output: text;
	sent: boolean;
	targetStartPosition, thirdTargetStartPosition: integer;

procedure InstallScript(statId: integer; var source: TProbeScript);
begin
	GetMem(Board.Stats[statId].Data, Length(source));
	Move(source[1], Board.Stats[statId].Data^, Length(source));
	Board.Stats[statId].DataLen := Length(source);
	Board.Stats[statId].DataPos := 0;
end;

procedure RunIfSendCase(flagPresent: boolean; rowTag: char);
var
	initialFlagPresent: integer;
begin
	BoardCreate;
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 2;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 3;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Stats[2].X := 12;
	Board.Stats[2].Y := 10;
	Board.Stats[2].Cycle := 4;
	Board.Tiles[12][10].Element := E_OBJECT;
	senderScript := '#IF READY #SEND VILLAIN:GO' + #13 +
		'#CYCLE 5' + #13 + '#END' + #13;
	openTargetScript := '@VILLAIN' + #13 + ':GO' + #13 +
		'#CYCLE 9' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	InstallScript(2, openTargetScript);
	Board.Stats[1].P2 := 0;
	Board.Stats[2].P2 := 0;
	WorldClearFlag('READY');
	if flagPresent then
		WorldSetFlag('READY');
	World.Info.Health := 91;
	RandSeed := 1234;
	initialFlagPresent := Ord(WorldGetFlagPosition('READY') >= 0);
	Write(output, rowTag,
		' ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos,
		' ', Board.Stats[1].DataLen, ' ', Board.Stats[1].P2,
		' ', Board.Stats[2].Cycle, ' ', Board.Stats[2].DataPos,
		' ', Board.Stats[2].DataLen, ' ', Board.Stats[2].P2,
		' ', initialFlagPresent);
	OopExecute(1, Board.Stats[1].DataPos, 'Conditional cross-object send');
	targetStartPosition := Board.Stats[2].DataPos;
	if targetStartPosition <> 0 then
		OopExecute(2, Board.Stats[2].DataPos, 'Conditional send target');
	WriteLn(output,
		' ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos,
		' ', Board.Stats[1].DataLen, ' ', Board.Stats[1].P2,
		' ', targetStartPosition, ' ', Board.Stats[2].DataPos,
		' ', Board.Stats[2].Cycle, ' ', Board.Stats[2].DataLen,
		' ', Board.Stats[2].P2, ' ', Board.StatCount,
		' ', World.Info.Health);
end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	WorldCreate;
	Assign(output, 'OOPSEND.OUT');
	Rewrite(output);

	{ A positive object send can enter its own locked label. }
	Board.StatCount := 1;
	senderScript := '@SENDER' + #13 + ':GO' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	Board.Stats[1].P2 := 1;
	sent := OopSend(1, 'GO', false);
	WriteLn(output, 'S ', Ord(sent), ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2);

	{ A negative in-world event respects the same object's lock. }
	Board.Stats[1].DataPos := 0;
	sent := OopSend(-1, 'GO', false);
	WriteLn(output, 'E ', Ord(sent), ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2);

	{ OopReadWord uppercases the command token; object and label source text may be lowercase. }
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 3;
	senderScript := '@SENDER' + #13;
	lockedTargetScript := '@VILLAIN' + #13 + ':HELLO' + #13;
	openTargetScript := '@villain' + #13 + ':hello' + #13;
	InstallScript(1, senderScript);
	InstallScript(2, lockedTargetScript);
	InstallScript(3, openTargetScript);
	Board.Stats[2].P2 := 1;
	sent := OopSend(1, 'VILLAIN:HELLO', false);
	WriteLn(output, 'X ', Ord(sent), ' ', Board.Stats[2].DataPos, ' ', Board.Stats[2].P2,
		' ', Board.Stats[3].DataPos, ' ', Board.Stats[3].P2);

	{ The game passes DataPos by reference; a self-send redirects this call. }
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 1;
	senderScript := '#SEND GO' + #13 + '#CYCLE 13' + #13 + '#END' + #13 +
		':GO' + #13 + '#CYCLE 17' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	Board.Stats[1].P2 := 1;
	OopExecute(1, Board.Stats[1].DataPos, 'Self send dispatch');
	WriteLn(output, 'D ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2);

	{ Parsed cross-object send continues locally; its target starts at the label. }
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 3;
	senderScript := '#SEND VILLAIN:HELLO' + #13 + '#CYCLE 5' + #13 + '#END' + #13;
	lockedTargetScript := '@VILLAIN' + #13 + ':HELLO' + #13 + '#CYCLE 3' + #13 + '#END' + #13;
	openTargetScript := '@villain' + #13 + ':hello' + #13 + '#CYCLE 9' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	InstallScript(2, lockedTargetScript);
	InstallScript(3, openTargetScript);
	Board.Stats[2].P2 := 1;
	OopExecute(1, Board.Stats[1].DataPos, 'Cross-object send dispatch');
	targetStartPosition := Board.Stats[3].DataPos;
	OopExecute(3, Board.Stats[3].DataPos, 'Villain target');
	WriteLn(output, 'Q ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2, ' ', Board.Stats[2].DataPos,
		' ', Board.Stats[2].P2, ' ', targetStartPosition, ' ', Board.Stats[3].DataPos,
		' ', Board.Stats[3].Cycle, ' ', Board.Stats[3].DataLen, ' ', Board.Stats[3].P2);

	{ An unknown command can fall through to a same-object label. }
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 1;
	senderScript := '#HELLO' + #13 + ':HELLO' + #13 + '#CYCLE 17' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	WriteLn(output, 'B ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2);
	OopExecute(1, Board.Stats[1].DataPos, 'Implicit label dispatch');
	WriteLn(output, 'I ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2);

	{ A colon-qualified unknown command can reposition a later unlocked object;
	  locked duplicate labels remain untouched and the sender continues locally. }
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 3;
	senderScript := '#VILLAIN:HELLO' + #13 + '#CYCLE 5' + #13 + '#END' + #13;
	lockedTargetScript := '@VILLAIN' + #13 + ':HELLO' + #13 + '#CYCLE 3' + #13 + '#END' + #13;
	openTargetScript := '@villain' + #13 + ':hello' + #13 + '#CYCLE 9' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	InstallScript(2, lockedTargetScript);
	InstallScript(3, openTargetScript);
	Board.Stats[2].P2 := 1;
	WriteLn(output, 'C ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2, ' ',
		Board.Stats[2].DataPos, ' ', Board.Stats[2].P2, ' ',
		Board.Stats[3].DataPos, ' ', Board.Stats[3].P2);
	OopExecute(1, Board.Stats[1].DataPos, 'Implicit cross-object dispatch');
	targetStartPosition := Board.Stats[3].DataPos;
	OopExecute(3, Board.Stats[3].DataPos, 'Implicit cross-object target');
	WriteLn(output, 'J ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2, ' ',
		Board.Stats[2].DataPos, ' ', Board.Stats[2].P2, ' ',
		targetStartPosition, ' ', Board.Stats[3].DataPos, ' ',
		Board.Stats[3].Cycle, ' ', Board.Stats[3].DataLen, ' ', Board.Stats[3].P2);

	{ A colon-qualified implicit command with duplicate targets but no matching label is silently skipped. }
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 3;
	senderScript := '#VILLAIN:HELLO' + #13 + '#CYCLE 7' + #13 + '#END' + #13;
	lockedTargetScript := '@VILLAIN' + #13 + ':OTHER' + #13 + '#CYCLE 3' + #13 + '#END' + #13;
	openTargetScript := '@villain' + #13 + ':world' + #13 + '#CYCLE 9' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	InstallScript(2, lockedTargetScript);
	InstallScript(3, openTargetScript);
	WriteLn(output, 'M ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2, ' ',
		Board.Stats[2].DataPos, ' ', Board.Stats[2].P2, ' ',
		Board.Stats[2].Cycle, ' ', Board.Stats[2].DataLen, ' ',
		Board.Stats[3].DataPos, ' ', Board.Stats[3].P2, ' ',
		Board.Stats[3].Cycle, ' ', Board.Stats[3].DataLen);
	OopExecute(1, Board.Stats[1].DataPos, 'Implicit missing cross-object label');
	WriteLn(output, 'N ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2, ' ',
		Board.Stats[2].DataPos, ' ', Board.Stats[2].P2, ' ',
		Board.Stats[2].Cycle, ' ', Board.Stats[2].DataLen, ' ',
		Board.Stats[3].DataPos, ' ', Board.Stats[3].P2, ' ',
		Board.Stats[3].Cycle, ' ', Board.Stats[3].DataLen);

	{ The nested #SEND executes only when the condition succeeds; a cross-object
	  label entry must retain its cursor while the sender continues locally. }
	RunIfSendCase(true, 'R');
	RunIfSendCase(false, 'F');

	{ A self-send to a label duplicated within the same object uses the first matching label. }
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 1;
	senderScript := '#SEND GO' + #13 + '#CYCLE 13' + #13 + '#END' + #13 +
		':GO' + #13 + '#CYCLE 17' + #13 + '#END' + #13 +
		':GO' + #13 + '#CYCLE 23' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	sent := OopSend(1, 'GO', false);
	WriteLn(output, 'U ', Ord(sent), ' ', Board.Stats[1].DataPos, ' ', Board.Stats[1].DataLen);
	Board.Stats[1].DataPos := 0;
	OopExecute(1, Board.Stats[1].DataPos, 'Duplicate self labels');
	WriteLn(output, 'V ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2, ' ', Board.StatCount);

	{ One send skips a locked duplicate and enters both later unlocked duplicates. }
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 4;
	senderScript := '#SEND VILLAIN:HELLO' + #13 + '#CYCLE 5' + #13 + '#END' + #13;
	lockedTargetScript := '@VILLAIN' + #13 + ':HELLO' + #13 + '#CYCLE 3' + #13 + '#END' + #13;
	openTargetScript := '@villain' + #13 + ':hello' + #13 + '#CYCLE 7' + #13 + '#END' + #13;
	thirdTargetScript := '@VILLAIN' + #13 + ':HELLO' + #13 + '#CYCLE 9' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	InstallScript(2, lockedTargetScript);
	InstallScript(3, openTargetScript);
	InstallScript(4, thirdTargetScript);
	Board.Stats[1].Cycle := 2;
	Board.Stats[2].Cycle := 3;
	Board.Stats[3].Cycle := 4;
	Board.Stats[4].Cycle := 6;
	Board.Stats[2].P2 := 1;
	World.Info.Health := 91;
	RandSeed := 1234;
	OopExecute(1, Board.Stats[1].DataPos, 'Duplicate cross-object sends');
	targetStartPosition := Board.Stats[3].DataPos;
	thirdTargetStartPosition := Board.Stats[4].DataPos;
	if targetStartPosition <> 0 then
		OopExecute(3, Board.Stats[3].DataPos, 'First unlocked duplicate');
	if thirdTargetStartPosition <> 0 then
		OopExecute(4, Board.Stats[4].DataPos, 'Second unlocked duplicate');
	WriteLn(output, 'W ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2, ' ',
		Board.Stats[2].DataPos, ' ', Board.Stats[2].Cycle, ' ',
		Board.Stats[2].DataLen, ' ', Board.Stats[2].P2, ' ',
		targetStartPosition, ' ', Board.Stats[3].DataPos, ' ',
		Board.Stats[3].Cycle, ' ', Board.Stats[3].DataLen, ' ', Board.Stats[3].P2, ' ',
		thirdTargetStartPosition, ' ', Board.Stats[4].DataPos, ' ',
		Board.Stats[4].Cycle, ' ', Board.Stats[4].DataLen, ' ', Board.Stats[4].P2, ' ',
		Board.StatCount, ' ', World.Info.Health, ' ',
		(RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF));

	{ Search must continue after an unlocked duplicate lacks the label and a later
	  duplicate with the label is locked; the next unlocked match receives it. }
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	Board.StatCount := 4;
	senderScript := '#SEND VILLAIN:GO' + #13 + '#CYCLE 5' + #13 + '#END' + #13;
	openTargetScript := '@villain' + #13 + ':OTHER' + #13 +
		'#CYCLE 3' + #13 + '#END' + #13;
	lockedTargetScript := '@VILLAIN' + #13 + ':GO' + #13 +
		'#CYCLE 7' + #13 + '#END' + #13;
	thirdTargetScript := '@VILLAIN' + #13 + ':go' + #13 +
		'#CYCLE 9' + #13 + '#END' + #13;
	InstallScript(1, senderScript);
	InstallScript(2, openTargetScript);
	InstallScript(3, lockedTargetScript);
	InstallScript(4, thirdTargetScript);
	Board.Stats[1].Cycle := 2;
	Board.Stats[2].Cycle := 3;
	Board.Stats[3].Cycle := 4;
	Board.Stats[3].P2 := 1;
	Board.Stats[4].Cycle := 6;
	World.Info.Health := 91;
	RandSeed := 1234;
	OopExecute(1, Board.Stats[1].DataPos, 'Interleaved duplicate sends');
	targetStartPosition := Board.Stats[4].DataPos;
	if targetStartPosition <> 0 then
		OopExecute(4, Board.Stats[4].DataPos, 'Eligible duplicate target');
	WriteLn(output, 'Z ', Board.Stats[1].Cycle, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen, ' ', Board.Stats[1].P2, ' ',
		Board.Stats[2].DataPos, ' ', Board.Stats[2].Cycle, ' ',
		Board.Stats[2].DataLen, ' ', Board.Stats[2].P2, ' ',
		Board.Stats[3].DataPos, ' ', Board.Stats[3].Cycle, ' ',
		Board.Stats[3].DataLen, ' ', Board.Stats[3].P2, ' ',
		targetStartPosition, ' ', Board.Stats[4].DataPos, ' ',
		Board.Stats[4].Cycle, ' ', Board.Stats[4].DataLen, ' ',
		Board.Stats[4].P2, ' ', Board.StatCount, ' ', World.Info.Health, ' ',
		(RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF));
	Close(output);
end.
