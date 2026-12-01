program OopThrowstarProbe;
uses Crt, Video, GameVars, Oop, Game, Sounds, Elements;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;

procedure RunCase(id: integer);
	var
		script: string[255];
		position: integer;
		targetElement: byte;
		fieldIndex: integer;
	begin
		WorldCreate;
		BoardCreate;
		Board.StatCount := 1;
		Board.Stats[1].X := 10;
		Board.Stats[1].Y := 10;
		Board.Stats[1].StepX := -1;
		Board.Stats[1].StepY := 1;
		Board.Stats[1].Cycle := 3;
		Board.Stats[1].DataPos := 0;
		Board.Tiles[10][10].Element := E_OBJECT;
		Board.Tiles[10][10].Color := $0F;
		Board.Tiles[9][11].Color := $2A;
		if id = 1 then
			targetElement := E_EMPTY
		else if id = 2 then begin
			targetElement := E_WATER;
			Board.Tiles[9][11].Color := $17;
		end else begin
			targetElement := E_SOLID;
			Board.Tiles[9][11].Color := $0F;
		end;
		Board.Tiles[9][11].Element := targetElement;
		SoundEnabled := true;
		SoundBlockQueueing := false;
		SoundCurrentPriority := -1;
		SoundBuffer := '';
		SoundBufferPos := 1;
		SoundDurationCounter := 0;
		SoundIsPlaying := false;
		script := '#THROWSTAR FLOW' + #13 + '#CYCLE 9' + #13;
		GetMem(Board.Stats[1].Data, Length(script));
		Move(script[1], Board.Stats[1].Data^, Length(script));
		Board.Stats[1].DataLen := Length(script);
		position := 0;
		OopExecute(1, position, 'THROWSTAR differential');

		Write(output, id, ' ', position, ' ', Board.Stats[1].Cycle,
			' ', Board.StatCount, ' ', Ord(Board.Tiles[10][10].Element),
			' ', Board.Tiles[10][10].Color, ' ', Ord(Board.Tiles[9][11].Element),
			' ', Board.Tiles[9][11].Color, ' ', Length(SoundBuffer));
		if Board.StatCount > 1 then begin
			with Board.Stats[2] do
				Write(output, ' ', X, ' ', Y, ' ', Cycle, ' ', P1, ' ', P2,
					' ', P3, ' ', StepX, ' ', StepY, ' ', Ord(Under.Element),
					' ', Under.Color, ' ', DataPos, ' ', DataLen);
		end else
			for fieldIndex := 1 to 12 do Write(output, ' -1');
		WriteLn(output);
	end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	InitElementsGame;
	Assign(output, 'OOPTHRW.OUT');
	Rewrite(output);
	RunCase(1);
	RunCase(2);
	RunCase(3);
	Close(output);
	Dispose(IoTmpBuf);
end.
