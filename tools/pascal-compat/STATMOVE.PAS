program StatMoveProbe;
uses Crt, Video, GameVars, Game;
const
	scriptData: char = 'X';
	MoveWriteCapacity = 1000;
type
	TMoveWrite = record
		X, Y, Color, Character: integer;
	end;
var
	output: text;
	x, moveDrawCount: integer;
	dataPtr: pointer;
	dataChar: char;
	MoveCellCaptureEnabled: boolean;
	MoveCellWriteCount: integer;
	MoveCellWriteOverflow: boolean;
	MoveCellWrites: array[1..MoveWriteCapacity] of TMoveWrite;
{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	MoveDrawCount := MoveDrawCount + 1;
	if MoveCellCaptureEnabled then begin
		MoveCellWriteCount := MoveCellWriteCount + 1;
		if MoveCellWriteCount > MoveWriteCapacity then
			MoveCellWriteOverflow := true
		else begin
			MoveCellWrites[MoveCellWriteCount].X := x;
			MoveCellWrites[MoveCellWriteCount].Y := y;
			MoveCellWrites[MoveCellWriteCount].Color := color;
			if Length(text) > 0 then
				MoveCellWrites[MoveCellWriteCount].Character := Ord(text[1])
			else
				MoveCellWrites[MoveCellWriteCount].Character := -1;
		end;
	end;
end;
{$F-}
procedure WriteSnapshot(var output: text; snapshotId: integer);
begin
	with Board.Stats[1] do begin
		Write(output, ' ', snapshotId, ' ', X, ' ', Y, ' ', StepX, ' ', StepY,
			' ', Cycle, ' ', Follower, ' ', Leader, ' ', Under.Element, ' ', Under.Color,
			' ', DataPos, ' ', DataLen, ' ', Ord(Data <> nil));
		dataPtr := Data;
		Move(dataPtr^, dataChar, 1);
		Write(output, ' ', Ord(dataChar));
	end;
	for x := 10 to 13 do
		Write(output, ' ', Board.Tiles[x][10].Element, ' ', Board.Tiles[x][10].Color);
	Write(output, ' ', moveDrawCount);
end;

procedure SetupPlayerMove(oldX, oldY, newX, newY: integer;
	darkBoard: boolean; torchTicks: integer);
	begin
		WorldCreate;
		BoardCreate;
		Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Element := E_EMPTY;
		Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Color := 0;
		FillChar(Board.Stats[0], SizeOf(TStat), 0);
		Board.StatCount := 0;
		Board.Stats[0].X := oldX;
		Board.Stats[0].Y := oldY;
		Board.Stats[0].Under.Element := E_EMPTY;
		Board.Stats[0].Under.Color := $07;
		Board.Tiles[oldX][oldY].Element := E_PLAYER;
		Board.Tiles[oldX][oldY].Color := $1F;
		Board.Tiles[newX][newY].Element := E_EMPTY;
		Board.Tiles[newX][newY].Color := $37;
		Board.Info.IsDark := darkBoard;
		World.Info.TorchTicks := torchTicks;
		MoveDrawCount := 0;
		MoveCellWriteCount := 0;
		MoveCellWriteOverflow := false;
	end;

procedure WritePlayerMoveSnapshot(var output: text; snapshotId: integer;
	oldX, oldY, newX, newY: integer);
	var
		index: integer;
	begin
		with Board.Stats[0] do begin
			Write(output, ' ', snapshotId, ' ', oldX, ' ', oldY, ' ', newX, ' ', newY,
				' ', X, ' ', Y, ' ', Under.Element, ' ', Under.Color,
				' ', Board.Tiles[oldX][oldY].Element, ' ', Board.Tiles[oldX][oldY].Color,
				' ', Board.Tiles[newX][newY].Element, ' ', Board.Tiles[newX][newY].Color,
				' ', Ord(Board.Info.IsDark), ' ', World.Info.TorchTicks,
				' ', moveDrawCount, ' ', MoveCellWriteCount);
		end;
		for index := 1 to MoveCellWriteCount do
			if index <= MoveWriteCapacity then
				Write(output, ' ', MoveCellWrites[index].X, ' ', MoveCellWrites[index].Y,
					' ', MoveCellWrites[index].Color, ' ', MoveCellWrites[index].Character);
	end;

procedure RunPlayerMove(var output: text; snapshotId: integer;
	oldX, oldY, newX, newY: integer; darkBoard: boolean; torchTicks: integer);
	begin
		SetupPlayerMove(oldX, oldY, newX, newY, darkBoard, torchTicks);
		MoveCellCaptureEnabled := true;
		MoveStat(0, newX, newY);
		MoveCellCaptureEnabled := false;
		WritePlayerMoveSnapshot(output, snapshotId, oldX, oldY, newX, newY);
	end;

procedure RunInactiveStatMove(var output: text; snapshotId, statId: integer;
	oldX, oldY, newX, newY: integer);
	var
		index: integer;
	begin
		WorldCreate;
		BoardCreate;
		Board.StatCount := 1;
		FillChar(Board.Stats[statId], SizeOf(TStat), 0);
		with Board.Stats[statId] do begin
			X := oldX;
			Y := oldY;
			StepX := -2;
			StepY := 3;
			Cycle := 7;
			Follower := -1;
			Leader := 1;
			Under.Element := E_EMPTY;
			Under.Color := $70;
			Data := @scriptData;
			DataPos := 1;
			DataLen := 1;
		end;
		Board.Tiles[oldX][oldY].Element := E_OBJECT;
		Board.Tiles[oldX][oldY].Color := $2B;
		Board.Tiles[newX][newY].Element := E_EMPTY;
		Board.Tiles[newX][newY].Color := $34;
		MoveDrawCount := 0;
		MoveCellWriteCount := 0;
		MoveCellWriteOverflow := false;
		MoveCellCaptureEnabled := true;
		MoveStat(statId, newX, newY);
		MoveCellCaptureEnabled := false;
		if MoveCellWriteOverflow then Halt(9);
		with Board.Stats[statId] do begin
			Write(output, ' ', snapshotId, ' ', statId, ' ', Board.StatCount,
				' ', oldX, ' ', oldY, ' ', newX, ' ', newY,
				' ', X, ' ', Y, ' ', StepX, ' ', StepY, ' ', Cycle,
				' ', Follower, ' ', Leader, ' ', Under.Element, ' ', Under.Color,
				' ', DataPos, ' ', DataLen, ' ', Ord(Data <> nil));
			if Data <> nil then begin
				dataPtr := Data;
				Move(dataPtr^, dataChar, 1);
				Write(output, ' ', Ord(dataChar));
			end else
				Write(output, ' -1');
		end;
		Write(output, ' ', Board.Tiles[oldX][oldY].Element,
			' ', Board.Tiles[oldX][oldY].Color,
			' ', Board.Tiles[newX][newY].Element,
			' ', Board.Tiles[newX][newY].Color,
			' ', MoveDrawCount, ' ', MoveCellWriteCount);
		for index := 1 to MoveCellWriteCount do
			if index <= MoveWriteCapacity then
				Write(output, ' ', MoveCellWrites[index].X, ' ', MoveCellWrites[index].Y,
					' ', MoveCellWrites[index].Color, ' ', MoveCellWrites[index].Character);
	end;

procedure RunInactiveStatRemove(var output: text; caseId, statId, tileX, tileY: integer);
	var
		index: integer;
	begin
		WorldCreate;
		BoardCreate;
		Board.StatCount := 1;
		FillChar(Board.Stats[1], SizeOf(TStat), 0);
		Board.Stats[1].Follower := 3;
		Board.Stats[1].Leader := 2;
		FillChar(Board.Stats[statId], SizeOf(TStat), 0);
		with Board.Stats[statId] do begin
			X := tileX;
			Y := tileY;
			StepX := -2;
			StepY := 3;
			Cycle := 7;
			Follower := 4;
			Leader := 5;
			Under.Element := E_EMPTY;
			Under.Color := $70;
			DataPos := 1;
			DataLen := 0;
			Data := nil;
		end;
		Board.Tiles[tileX][tileY].Element := E_OBJECT;
		Board.Tiles[tileX][tileY].Color := $2B;
		CurrentStatTicked := 4;
		MoveDrawCount := 0;
		MoveCellWriteCount := 0;
		MoveCellWriteOverflow := false;
		MoveCellCaptureEnabled := true;
		RemoveStat(statId);
		MoveCellCaptureEnabled := false;
		if MoveCellWriteOverflow then Halt(10);
		with Board.Stats[statId] do
			Write(output, ' ', caseId, ' ', statId, ' ', Board.StatCount,
				' ', CurrentStatTicked, ' ', Board.Stats[1].Follower,
				' ', Board.Stats[1].Leader, ' ', X, ' ', Y,
				' ', StepX, ' ', StepY, ' ', Cycle,
				' ', Follower, ' ', Leader, ' ', Under.Element, ' ', Under.Color,
				' ', DataPos, ' ', DataLen, ' ', Ord(Data <> nil),
				' ', Board.Tiles[tileX][tileY].Element, ' ', Board.Tiles[tileX][tileY].Color,
				' ', MoveDrawCount, ' ', MoveCellWriteCount);
		for index := 1 to MoveCellWriteCount do
			if index <= MoveWriteCapacity then
				Write(output, ' ', MoveCellWrites[index].X, ' ', MoveCellWrites[index].Y,
					' ', MoveCellWrites[index].Color, ' ', MoveCellWrites[index].Character);
	end;

procedure RunInactiveStatRemoveReuse(var output: text; caseId, statId, tileX, tileY: integer);
	var
		index: integer;
		removedStatCount, removedTick, removedDataLen: integer;
		removedDataPresent, reusedBlock: integer;
		template: TStat;
		replacement: string[1];
	begin
		WorldCreate;
		BoardCreate;
		Board.StatCount := 1;
		FillChar(Board.Stats[1], SizeOf(TStat), 0);
		Board.Stats[1].Follower := 3;
		Board.Stats[1].Leader := 2;
		FillChar(Board.Stats[statId], SizeOf(TStat), 0);
		with Board.Stats[statId] do begin
			X := tileX;
			Y := tileY;
			Under.Element := E_EMPTY;
			Under.Color := $70;
			DataPos := 1;
			GetMem(Data, 1);
			if Data = nil then Halt(11);
			Data^ := 'Q';
			DataLen := 1;
		end;
		Board.Tiles[tileX][tileY].Element := E_OBJECT;
		Board.Tiles[tileX][tileY].Color := $2B;
		Board.Tiles[10][10].Element := E_EMPTY;
		Board.Tiles[10][10].Color := $07;
		CurrentStatTicked := 4;
		MoveDrawCount := 0;
		MoveCellWriteCount := 0;
		MoveCellWriteOverflow := false;
		MoveCellCaptureEnabled := true;
		RemoveStat(statId);
		removedStatCount := Board.StatCount;
		removedTick := CurrentStatTicked;
		removedDataLen := Board.Stats[statId].DataLen;
		removedDataPresent := Ord(Board.Stats[statId].Data <> nil);
		FillChar(template, SizeOf(TStat), 0);
		replacement[0] := Chr(1);
		replacement[1] := 'R';
		template.Data := @replacement[1];
		template.DataLen := 1;
		AddStat(10, 10, E_OBJECT, $2A, 4, template);
		MoveCellCaptureEnabled := false;
		if Board.Stats[1].Data = nil then Halt(12);
		reusedBlock := Ord(Board.Stats[statId].Data = Board.Stats[1].Data);
		dataPtr := Board.Stats[1].Data;
		Move(dataPtr^, dataChar, 1);
		if MoveCellWriteOverflow then Halt(13);
		Write(output, ' ', caseId, ' ', statId, ' ', removedStatCount,
			' ', removedTick, ' ', removedDataLen, ' ', removedDataPresent,
			' ', Board.StatCount, ' ', Board.Stats[1].DataLen,
			' ', Ord(Board.Stats[1].Data <> nil), ' ', Ord(dataChar),
			' ', reusedBlock, ' ', Board.Tiles[tileX][tileY].Element,
			' ', Board.Tiles[tileX][tileY].Color,
			' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
			' ', MoveDrawCount, ' ', MoveCellWriteCount);
		for index := 1 to MoveCellWriteCount do
			if index <= MoveWriteCapacity then
				Write(output, ' ', MoveCellWrites[index].X, ' ', MoveCellWrites[index].Y,
					' ', MoveCellWrites[index].Color, ' ', MoveCellWrites[index].Character);
	end;

procedure RunInactiveStatRemoveAlias(var output: text; caseId, statId, tileX, tileY: integer);
	var
		index: integer;
		removedStatCount, removedTick, removedDataLen, removedDataPresent: integer;
		removedDataByte, reusedBlock: integer;
		template: TStat;
		replacement: string[1];
	begin
		WorldCreate;
		BoardCreate;
		Board.StatCount := 1;
		FillChar(Board.Stats[1], SizeOf(TStat), 0);
		Board.Stats[1].X := 10;
		Board.Stats[1].Y := 10;
		Board.Stats[1].Follower := 3;
		Board.Stats[1].Leader := 2;
		FillChar(Board.Stats[statId], SizeOf(TStat), 0);
		with Board.Stats[statId] do begin
			X := tileX;
			Y := tileY;
			Under.Element := E_EMPTY;
			Under.Color := $70;
			DataPos := 1;
			GetMem(Data, 1);
			if Data = nil then Halt(14);
			dataPtr := Data;
			dataChar := 'Q';
			Move(dataChar, dataPtr^, 1);
			DataLen := 1;
		end;
		Board.Stats[1].Data := Board.Stats[statId].Data;
		Board.Stats[1].DataLen := 1;
		Board.Tiles[tileX][tileY].Element := E_OBJECT;
		Board.Tiles[tileX][tileY].Color := $2B;
		Board.Tiles[10][10].Element := E_EMPTY;
		Board.Tiles[10][10].Color := $07;
		CurrentStatTicked := 4;
		MoveDrawCount := 0;
		MoveCellWriteCount := 0;
		MoveCellWriteOverflow := false;
		MoveCellCaptureEnabled := true;
		RemoveStat(statId);
		removedStatCount := Board.StatCount;
		removedTick := CurrentStatTicked;
		removedDataLen := Board.Stats[statId].DataLen;
		removedDataPresent := Ord(Board.Stats[statId].Data <> nil);
		dataPtr := Board.Stats[statId].Data;
		Move(dataPtr^, dataChar, 1);
		removedDataByte := Ord(dataChar);
		FillChar(template, SizeOf(TStat), 0);
		replacement[0] := Chr(1);
		replacement[1] := 'R';
		template.Data := @replacement[1];
		template.DataLen := 1;
		AddStat(10, 10, E_OBJECT, $2A, 4, template);
		MoveCellCaptureEnabled := false;
		if Board.Stats[1].Data = nil then Halt(15);
		dataPtr := Board.Stats[1].Data;
		Move(dataPtr^, dataChar, 1);
		reusedBlock := Ord(Board.Stats[statId].Data = Board.Stats[1].Data);
		if MoveCellWriteOverflow then Halt(16);
		Write(output, ' ', caseId, ' ', statId, ' ', removedStatCount,
			' ', removedTick, ' ', removedDataLen, ' ', removedDataPresent,
			' ', removedDataByte, ' ', Board.StatCount, ' ', Board.Stats[1].DataLen,
			' ', Ord(Board.Stats[1].Data <> nil), ' ', Ord(dataChar), ' ', reusedBlock,
			' ', Board.Tiles[tileX][tileY].Element, ' ', Board.Tiles[tileX][tileY].Color,
			' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
			' ', MoveDrawCount, ' ', MoveCellWriteCount);
		for index := 1 to MoveCellWriteCount do
			if index <= MoveWriteCapacity then
				Write(output, ' ', MoveCellWrites[index].X, ' ', MoveCellWrites[index].Y,
					' ', MoveCellWrites[index].Color, ' ', MoveCellWrites[index].Character);
	end;
begin
	New(IoTmpBuf);
	MoveCellCaptureEnabled := false;
	VideoWriteText := CaptureWrite;
	WorldCreate;
	BoardCreate;
	FillChar(Board.Stats[1], SizeOf(TStat), 0);
	Board.StatCount := 1;
	with Board.Stats[1] do begin
		X := 10;
		Y := 10;
		StepX := -2;
		StepY := 3;
		Cycle := 7;
		Follower := 2;
		Leader := 3;
		Under.Element := E_EMPTY;
		Under.Color := $70;
		Data := @scriptData;
		DataPos := 1;
		DataLen := 1;
	end;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $2B;
	Board.Tiles[11][10].Element := E_EMPTY;
	Board.Tiles[11][10].Color := $34;
	Board.Tiles[12][10].Element := E_WATER;
	Board.Tiles[12][10].Color := $1F;
	Board.Tiles[13][10].Element := E_WATER;
	Board.Tiles[13][10].Color := $4E;
	CurrentStatTicked := 5;
	moveDrawCount := 0;
	Assign(output, 'STATMOVE.OUT');
	Rewrite(output);
	Write(output, 'move');
	MoveStat(1, 11, 10);
	WriteSnapshot(output, 1);
	MoveStat(1, 12, 10);
	WriteSnapshot(output, 2);
	MoveStat(1, 13, 10);
	WriteSnapshot(output, 3);
	Write(output, ' 4');
	RunPlayerMove(output, 1, 30, 13, 31, 13, true, 200);
	RunPlayerMove(output, 2, 1, 1, 60, 25, true, 200);
	RunPlayerMove(output, 3, 30, 13, 31, 13, false, 0);
	RunPlayerMove(output, 4, 30, 13, 31, 13, true, 0);
	Write(output, ' -606 3');
	RunInactiveStatMove(output, 1, 2, 10, 10, 11, 10);
	RunInactiveStatMove(output, 2, 2, 10, 10, 0, 10);
	RunInactiveStatMove(output, 3, 151, 60, 25, 61, 26);
	Write(output, ' -707 2');
	RunInactiveStatRemove(output, 1, 2, 10, 10);
	RunInactiveStatRemove(output, 2, 151, 61, 26);
	Write(output, ' -808 1');
	RunInactiveStatRemoveReuse(output, 1, 151, 61, 26);
	Write(output, ' -809 1');
	RunInactiveStatRemoveAlias(output, 1, 151, 61, 26);
	if MoveCellWriteOverflow then Halt(8);
	WriteLn(output);
	Close(output);
end.
