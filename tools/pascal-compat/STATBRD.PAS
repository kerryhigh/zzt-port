program StatBoardChangeProbe;
uses Crt, Video, GameVars, Game;
const
	boardZeroScript: array[1..7] of char = ('A', '0', '1', '2', '3', '4', '5');
	boardOneScript: array[1..7] of char = ('B', '9', '8', '7', '6', '5', '4');
var
	output: text;
	worldFile: file;
	statTemplate: TStat;
	statId, i, worldByteCount, bytesRead: integer;
	worldBytes: array[0..8191] of byte;
	scriptBytes: array[0..6] of char;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

procedure ConfigureBoard(boardId, playerX, playerY: integer; scriptData: pointer);
begin
	World.Info.CurrentBoard := boardId;
	BoardCreate;
	Board.Stats[0].X := playerX;
	Board.Stats[0].Y := playerY;
	Board.Tiles[playerX][playerY].Element := E_PLAYER;
	Board.Tiles[playerX][playerY].Color := ElementDefs[E_PLAYER].Color;
	Board.Tiles[10][10].Element := E_EMPTY;
	Board.Tiles[10][10].Color := $34;
	Board.Tiles[11][10].Element := E_EMPTY;
	Board.Tiles[11][10].Color := $51;

	FillChar(statTemplate, SizeOf(statTemplate), 0);
	statTemplate.Data := scriptData;
	statTemplate.DataLen := 7;
	statTemplate.Cycle := 9;
	AddStat(10, 10, E_OBJECT, $2A, 9, statTemplate);
	Board.Stats[1].DataPos := 1;
	Board.Stats[1].Follower := 2;
	Board.StatCount := 2;
	Board.Stats[2] := Board.Stats[1];
	Board.Stats[2].X := 11;
	Board.Stats[2].Y := 10;
	Board.Stats[2].DataPos := 4;
	Board.Stats[2].Follower := -1;
	Board.Stats[2].Leader := 1;
	Board.Stats[2].Under := Board.Tiles[11][10];
	Board.Tiles[11][10].Element := E_OBJECT;
	Board.Tiles[11][10].Color := $5B;
end;

procedure WriteSnapshot(checkpoint: integer);
begin
	WorldSave('STATBRD', '.ZZT');
	Assign(worldFile, 'STATBRD.ZZT');
	Reset(worldFile, 1);
	worldByteCount := FileSize(worldFile);
	if worldByteCount > SizeOf(worldBytes) then Halt(3);
	BlockRead(worldFile, worldBytes, worldByteCount, bytesRead);
	Close(worldFile);
	if bytesRead <> worldByteCount then Halt(4);

	Write(output, checkpoint,
		' ', World.Info.CurrentBoard,
		' ', Board.StatCount,
		' ', Board.Stats[0].X, ' ', Board.Stats[0].Y,
		' ', Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Element,
		' ', Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Color,
		' ', Ord(Board.Stats[1].Data = Board.Stats[2].Data));
	for statId := 1 to 2 do begin
		with Board.Stats[statId] do begin
			Write(output,
				' ', X, ' ', Y, ' ', Cycle, ' ', Follower, ' ', Leader,
				' ', Under.Element, ' ', Under.Color,
				' ', DataPos, ' ', DataLen, ' ', Ord(Data <> nil));
			Move(Data^, scriptBytes, SizeOf(scriptBytes));
			for i := 0 to 6 do Write(output, ' ', Ord(scriptBytes[i]));
		end;
	end;

	Write(output, ' ', worldByteCount);
	for i := 0 to worldByteCount - 1 do Write(output, ' ', worldBytes[i]);
	WriteLn(output);
	Flush(output);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	WorldCreate;
	World.BoardCount := 1;
	World.BoardData[1] := nil;
	World.BoardLen[1] := 0;
	Assign(output, 'STATBRD.OUT');
	Rewrite(output);
	Write(output, 'STATBRD ');

	ConfigureBoard(0, 2, 3, @boardZeroScript);
	BoardClose;
	ConfigureBoard(1, 4, 5, @boardOneScript);
	BoardClose;
	BoardOpen(1);
	BoardChange(0);
	WriteSnapshot(1);
	BoardChange(1);
	WriteSnapshot(2);

	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
