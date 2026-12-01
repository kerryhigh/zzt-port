program StatRemoveAliasProbe;
uses Crt, Video, GameVars, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
const
	dataA: string[27] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZA';
	dataB: string[8] = 'B-DATA!!';
	dataC: string[9] = 'C-DATA!!!';
	replacement: array[1..27] of char =
		('0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
		 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L',
		 'M', 'N', 'O', 'P', 'Q');
var
	output: text;
	aliasData: pointer;
	template: TStat;
	statId: integer;
	dataByte: integer;
	dataPtr: pointer;
	dataChar: char;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	WorldCreate;
	BoardCreate;
	FillChar(Board.Stats[1], SizeOf(TStat) * 4, 0);
	Board.StatCount := 4;
	Board.Stats[1].X := 10;
	Board.Stats[2].X := 11;
	Board.Stats[3].X := 12;
	Board.Stats[4].X := 13;
	for statId := 1 to 4 do begin
		Board.Stats[statId].Y := 10;
		Board.Stats[statId].Cycle := statId * 3;
		Board.Stats[statId].StepX := statId - 2;
		Board.Stats[statId].StepY := 2 - statId;
		Board.Stats[statId].Under.Element := E_EMPTY;
		Board.Stats[statId].Under.Color := $70 + statId;
		Board.Tiles[Board.Stats[statId].X][10].Element := E_OBJECT;
		Board.Tiles[Board.Stats[statId].X][10].Color := $2A + statId;
	end;
	GetMem(Board.Stats[1].Data, Length(dataA));
	Move(dataA[1], Board.Stats[1].Data^, Length(dataA));
	Board.Stats[1].DataLen := Length(dataA);
	Board.Stats[1].DataPos := 5;
	aliasData := Board.Stats[1].Data;
	Board.Stats[2].Data := aliasData;
	Board.Stats[2].DataLen := Board.Stats[1].DataLen;
	Board.Stats[2].DataPos := 2;
	GetMem(Board.Stats[3].Data, Length(dataB));
	Move(dataB[1], Board.Stats[3].Data^, Length(dataB));
	Board.Stats[3].DataLen := Length(dataB);
	GetMem(Board.Stats[4].Data, Length(dataC));
	Move(dataC[1], Board.Stats[4].Data^, Length(dataC));
	Board.Stats[4].DataLen := Length(dataC);
	Board.Stats[1].Follower := 4;
	Board.Stats[1].Leader := 2;
	Board.Stats[2].Follower := 4;
	Board.Stats[2].Leader := 3;
	Board.Stats[3].Follower := 2;
	Board.Stats[3].Leader := 1;
	Board.Stats[4].Follower := 0;
	Board.Stats[4].Leader := 4;
	CurrentStatTicked := 4;
	RemoveStat(1);
	Assign(output, 'STATRMV.OUT');
	Rewrite(output);
	Write(output, 'capture ', Board.StatCount, ' ', CurrentStatTicked,
		' ', Ord(Board.Stats[1].Data = aliasData), ' ', Board.Stats[1].DataLen,
		' ', Board.Stats[1].DataPos);
	dataPtr := Board.Stats[1].Data;
	Move(dataPtr^, dataChar, 1);
	Write(output, ' ', Ord(dataChar),
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color);
	for statId := 1 to Board.StatCount do with Board.Stats[statId] do
		Write(output, ' ', X, ' ', Y, ' ', StepX, ' ', StepY, ' ', Cycle,
			' ', Follower, ' ', Leader, ' ', DataPos, ' ', DataLen,
			' ', Ord(Data <> nil));
	RemoveStat(1);
	Write(output, ' ', Board.StatCount, ' ', CurrentStatTicked,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color);
	for statId := 1 to Board.StatCount do with Board.Stats[statId] do
		Write(output, ' ', X, ' ', Y, ' ', StepX, ' ', StepY, ' ', Cycle,
			' ', Follower, ' ', Leader, ' ', DataPos, ' ', DataLen,
			' ', Ord(Data <> nil));
	FillChar(template, SizeOf(template), 0);
	template.Data := @replacement[1];
	template.DataLen := SizeOf(replacement);
	Board.Tiles[14][10].Element := E_EMPTY;
	Board.Tiles[14][10].Color := $70;
	AddStat(14, 10, E_OBJECT, $0F, 4, template);
	Write(output, ' ', Board.StatCount, ' ', CurrentStatTicked,
		' ', Ord(Board.Stats[3].Data = aliasData), ' ', Board.Stats[3].DataLen,
		' ', Board.Tiles[14][10].Element, ' ', Board.Tiles[14][10].Color);
	dataPtr := Board.Stats[3].Data;
	for dataByte := 1 to SizeOf(replacement) do begin
		Move(dataPtr^, dataChar, 1);
		Write(output, ' ', Ord(dataChar));
		AdvancePointer(dataPtr, 1);
	end;
	WriteLn(output);
	Close(output);
end.
