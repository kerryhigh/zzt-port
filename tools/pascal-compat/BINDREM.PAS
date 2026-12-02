program BindRemoveAliasProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
const
	sourceScript: string[255] = '#BIND TARGET'#13'#END'#13;
	targetScript: string[255] = '@TARGET'#13'#CYCLE 9'#13'#END'#13;
var
	output: text;

procedure CaptureScenario(labelText: string; removedX: integer; targetData: pointer);
	var
		dataPtr: pointer;
		byteIndex: integer;
		dataByte: byte;
	begin
		with Board.Stats[1] do begin
			Write(output, labelText, ' ', Board.StatCount, ' ', CurrentStatTicked,
				' ', Board.Tiles[removedX][10].Element, ' ', Board.Tiles[removedX][10].Color,
				' ', X, ' ', Y, ' ', StepX, ' ', StepY, ' ', Cycle,
				' ', Follower, ' ', Leader, ' ', Under.Element, ' ', Under.Color,
				' ', DataPos, ' ', DataLen, ' ', Ord(Data <> nil),
				' ', Ord(Data = targetData));
			dataPtr := Data;
			for byteIndex := 1 to 22 do begin
				if (Data <> nil) and (DataLen >= byteIndex) then begin
					Move(dataPtr^, dataByte, 1);
					Write(output, ' ', dataByte);
					dataPtr := Ptr(Seg(dataPtr^), Ofs(dataPtr^) + 1);
				end else begin
					Write(output, ' -1');
				end;
			end;
		end;
		WriteLn(output);
	end;

procedure RunScenario(removeTargetFirst: boolean; labelText: string);
	var
		position: integer;
		removedX: integer;
		targetData: pointer;
	begin
		WorldCreate;
		BoardCreate;
		FillChar(Board.Stats[1], SizeOf(TStat) * 2, 0);
		Board.StatCount := 2;
		Board.Stats[1].X := 10;
		Board.Stats[1].Y := 10;
		Board.Stats[1].Cycle := 4;
		Board.Stats[1].Follower := 2;
		Board.Stats[1].Leader := 0;
		Board.Stats[1].Under.Element := E_WATER;
		Board.Stats[1].Under.Color := $1E;
		Board.Tiles[10][10].Element := E_OBJECT;
		Board.Tiles[10][10].Color := $2A;
		GetMem(Board.Stats[1].Data, Length(sourceScript));
		Move(sourceScript[1], Board.Stats[1].Data^, Length(sourceScript));
		Board.Stats[1].DataLen := Length(sourceScript);

		Board.Stats[2].X := 11;
		Board.Stats[2].Y := 10;
		Board.Stats[2].Cycle := 5;
		Board.Stats[2].Follower := 1;
		Board.Stats[2].Leader := 1;
		Board.Stats[2].Under.Element := E_EMPTY;
		Board.Stats[2].Under.Color := $73;
		Board.Tiles[11][10].Element := E_OBJECT;
		Board.Tiles[11][10].Color := $2B;
		GetMem(Board.Stats[2].Data, Length(targetScript));
		Move(targetScript[1], Board.Stats[2].Data^, Length(targetScript));
		Board.Stats[2].DataLen := Length(targetScript);
		targetData := Board.Stats[2].Data;
		CurrentStatTicked := 2;

		position := 0;
		OopExecute(1, position, 'Bind/remove recipient lifetime');
		if (Board.Stats[1].Data <> targetData) or
			(Board.Stats[2].Data <> targetData) or
			(Board.Stats[1].Cycle <> 9) then Halt(2);

		if removeTargetFirst then begin
			RemoveStat(2);
			removedX := 11;
		end else begin
			RemoveStat(1);
			removedX := 10;
		end;
		if Board.StatCount <> 1 then Halt(3);

		position := 0;
		OopExecute(1, position, 'Bound script after stat removal');
		if (Board.Stats[1].Data <> targetData) or
			(Board.Stats[1].Cycle <> 9) then Halt(4);
		CaptureScenario(labelText, removedX, targetData);

		RemoveStat(1);
		if Board.StatCount <> 0 then Halt(5);
	end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	Assign(output, 'BINDREM.OUT');
	Rewrite(output);
	RunScenario(false, 'SOURCE');
	RunScenario(true, 'RECIPIENT');
	Close(output);
end.
