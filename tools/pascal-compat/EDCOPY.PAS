program EditorSetAndCopyTileProbe;
uses Crt, Video, GameVars, Game, Editor;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	dataPtr: pointer;
	sourceByte, pastedByte0, pastedByte1, pastedByte2, pastedByte3: byte;
	sourceCode: array[0 .. 3] of byte;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	Board.StatCount := 0;
	Board.Stats[0].X := 31;
	Board.Stats[0].Y := 12;
	Board.Tiles[30][12].Element := E_SOLID;
	Board.Tiles[30][12].Color := $0F;
	Board.Tiles[31][12].Element := E_PLAYER;
	Board.Tiles[31][12].Color := $0F;
	Board.Tiles[32][12].Element := E_SOLID;
	Board.Tiles[32][12].Color := $0F;
	EditorLoop;

	Assign(output, 'EDCOPY.OUT');
	Rewrite(output);
	WriteLn(output, 'S ', Board.Tiles[30][12].Element, ' ',
		Board.Tiles[30][12].Color, ' ', Board.Stats[0].Cycle, ' ',
		Board.Stats[0].P1, ' ', Board.Stats[0].P2, ' ', Board.Stats[0].P3, ' ',
		Board.Tiles[32][12].Element, ' ', Board.Tiles[32][12].Color, ' ',
		Board.StatCount);
	WriteLn(output, 'U ', Board.Stats[0].StepX, ' ', Board.Stats[0].StepY);
	Close(output);

	Board.StatCount := 0;
	FillChar(Board.Stats[0], SizeOf(TStat), 0);
	FillChar(Board.Stats[1], SizeOf(TStat) * MAX_STAT, 0);
	Board.Stats[0].X := 31;
	Board.Stats[0].Y := 12;
	Board.Tiles[30][12].Element := E_SOLID;
	Board.Tiles[30][12].Color := $0F;
	Board.Tiles[31][12].Element := E_PLAYER;
	Board.Tiles[31][12].Color := $0F;
	Board.Tiles[34][12].Element := E_SOLID;
	Board.Tiles[34][12].Color := $0F;
	Board.Stats[0].StepX := -2;
	Board.Stats[0].StepY := 3;
	Board.Stats[0].Cycle := 5;
	Board.Stats[0].P1 := 17;
	Board.Stats[0].P2 := 34;
	Board.Stats[0].P3 := 51;
	Board.Stats[0].Follower := -4;
	Board.Stats[0].Leader := 8;
	Board.Stats[0].DataLen := 4;
	sourceCode[0] := Ord('A');
	sourceCode[1] := 13;
	sourceCode[2] := 0;
	sourceCode[3] := Ord('Z');
	GetMem(Board.Stats[0].Data, Board.Stats[0].DataLen);
	Move(sourceCode, Board.Stats[0].Data^, Board.Stats[0].DataLen);
	AddStat(30, 12, E_OBJECT, $1E, 5, Board.Stats[0]);
	Board.Stats[1].DataPos := 3;
	EditorLoop;
	dataPtr := Board.Stats[1].Data;
	Move(dataPtr^, sourceByte, 1);
	dataPtr := Board.Stats[2].Data;
	Move(dataPtr^, pastedByte0, 1);
	AdvancePointer(dataPtr, 1);
	Move(dataPtr^, pastedByte1, 1);
	AdvancePointer(dataPtr, 1);
	Move(dataPtr^, pastedByte2, 1);
	AdvancePointer(dataPtr, 1);
	Move(dataPtr^, pastedByte3, 1);
	Assign(output, 'EDCOPY.OUT');
	Append(output);
	WriteLn(output, 'T ', Board.StatCount, ' ', Board.Tiles[30][12].Element, ' ',
		Board.Tiles[30][12].Color, ' ', Board.Tiles[34][12].Element, ' ',
		Board.Tiles[34][12].Color);
	WriteLn(output, 'P ', Board.Stats[2].X, ' ', Board.Stats[2].Y, ' ',
		Board.Stats[2].StepX, ' ', Board.Stats[2].StepY, ' ', Board.Stats[2].Cycle, ' ',
		Board.Stats[2].P1, ' ', Board.Stats[2].P2, ' ', Board.Stats[2].P3, ' ',
		Board.Stats[2].Follower, ' ', Board.Stats[2].Leader, ' ',
		Board.Stats[2].Under.Element, ' ', Board.Stats[2].Under.Color, ' ',
		Board.Stats[2].DataPos, ' ', Board.Stats[2].DataLen);
	WriteLn(output, 'D ', sourceByte, ' ', pastedByte0, ' ', pastedByte1, ' ',
		pastedByte2, ' ', pastedByte3);
	Close(output);
end.
