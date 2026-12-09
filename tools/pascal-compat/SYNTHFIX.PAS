{ Synthetic, redistributable serialization fixtures from original Pascal. }
{ This probe calls the reconstructed WorldCreate, BoardClose, and WorldSave. }
program SYNTHFIX;
uses Crt, Video, GameVars, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	boardFile: file;
	boardLength: word;
	i: integer;
begin
	{ Match ordinary ZZT startup and suppress only captured display output. }
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	WorldCreate;

	{ Replace indeterminate reserved/pointer bytes with controlled values. }
	World.Info.unk1 := 0;
	for i := 0 to 13 do World.Info.unkPad[i] := 0;
	Board.Info.StartPlayerX := 0;
	Board.Info.StartPlayerY := 0;
	for i := 70 to 85 do Board.Info.unkPad[i] := 0;
	for i := 0 to Board.StatCount do
		with Board.Stats[i] do begin
			P1 := 0;
			P2 := 0;
			P3 := 0;
			StepX := 0;
			StepY := 0;
			Follower := 0;
			Leader := 0;
			Data := nil;
			DataPos := 0;
			DataLen := 0;
			unk1 := nil;
			unk2 := nil;
		end;

	World.Info.Name := 'SYNTH';
	Board.Name := 'Synthetic verification board';
	Board.Info.Message := 'Synthetic engine compatibility fixture.';
	Board.Info.StartPlayerX := Board.Stats[0].X;
	Board.Info.StartPlayerY := Board.Stats[0].Y;

	{ .BRD export is the original DOS length word plus BoardClose payload. }
	BoardClose;
	boardLength := World.BoardLen[World.Info.CurrentBoard];
	Assign(boardFile, 'SYNTH.BRD');
	Rewrite(boardFile, 1);
	BlockWrite(boardFile, boardLength, SizeOf(boardLength));
	BlockWrite(boardFile, World.BoardData[World.Info.CurrentBoard]^, boardLength);
	Close(boardFile);

	{ Generate the paired world and saved-game records through WorldSave. }
	World.Info.IsSave := false;
	WorldSave('SYNTH', '.ZZT');
	World.Info.IsSave := true;
	WorldSave('SYNTH', '.SAV');
end.
