program ItemTouchMessageProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	deltaX, deltaY: integer;
	i: integer;
	objectScript: string[255];

procedure ResetCase(element: byte; ammo, gems, health, score: integer);
	begin
		BoardCreate;
		GameStateElement := E_PLAYER;
		World.Info.Ammo := ammo;
		World.Info.Gems := gems;
		World.Info.Health := health;
		World.Info.Score := score;
		Board.Stats[0].X := 3;
		Board.Stats[0].Y := 3;
		Board.Tiles[3][3].Element := E_PLAYER;
		Board.StatCount := 1;
		FillChar(Board.Stats[1], SizeOf(Board.Stats[1]), 0);
		Board.Stats[1].X := 10;
		Board.Stats[1].Y := 10;
		Board.Stats[1].Under.Element := E_EMPTY;
		Board.Stats[1].Under.Color := $70;
		Board.Stats[1].Data := Ptr(Seg(objectScript), Ofs(objectScript) + 1);
		Board.Stats[1].DataPos := 0;
		Board.Stats[1].DataLen := Length(objectScript);
		Board.Tiles[10][10].Element := E_OBJECT;
		Board.Tiles[10][10].Color := $2A;
		Board.Tiles[11][10].Element := element;
		Board.Tiles[11][10].Color := $2F;
		MessageAmmoNotShown := element = E_AMMO;
		MessageGemNotShown := element = E_GEM;
		FillChar(Board.Info.Message, SizeOf(Board.Info.Message), 0);
		SoundBlockQueueing := false;
		SoundCurrentPriority := -1;
		SoundIsPlaying := false;
		SoundBuffer := '';
		SoundBufferPos := 1;
	end;

procedure WriteMessageRow(labelText: string; messageFlag: boolean; tileX: integer);
	begin
		Write(output, labelText, ' ', World.Info.Ammo, ' ', World.Info.Gems, ' ',
			World.Info.Health, ' ', World.Info.Score, ' ',
			Ord(Board.Tiles[tileX][10].Element), ' ', Ord(Board.Tiles[tileX][10].Color), ' ',
			Ord(messageFlag), ' ', SoundCurrentPriority, ' ', Length(SoundBuffer));
		for i := 1 to 8 do begin
			if i <= Length(SoundBuffer) then
				Write(output, ' ', Ord(SoundBuffer[i]))
			else
				Write(output, ' 0');
		end;
		WriteLn(output, ' ', Length(Board.Info.Message), ' ', Board.StatCount, ' ',
			Board.Stats[1].DataPos, ' ', Board.Stats[2].X, ' ', Board.Stats[2].Y, ' ',
			Board.Stats[2].P2, ' ', deltaX, ' ', deltaY);
		Write(output, labelText, '-text ', Length(Board.Info.Message));
		for i := 1 to Length(Board.Info.Message) do
			Write(output, ' ', Ord(Board.Info.Message[i]));
		WriteLn(output);
		Flush(output);
	end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	TickTimeDuration := 4;
	New(IoTmpBuf);
	Assign(output, 'ITEMMSG.OUT');
	Rewrite(output);
	WorldCreate;
	GameStateElement := E_PLAYER;
	DebugEnabled := false;
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
	objectScript := '@TARGET'#13':ITEM'#13;

	ResetCase(E_AMMO, 7, 0, 100, 50);
	deltaX := 3;
	deltaY := -2;
	ElementDefs[E_AMMO].TouchProc(11, 10, 0, deltaX, deltaY);
	if (World.Info.Ammo <> 12) or (Board.Tiles[11][10].Element <> E_EMPTY) then Halt(1);
	if MessageAmmoNotShown or (Board.StatCount <> 2) then Halt(2);
	if (Board.Stats[2].X <> 0) or (Board.Stats[2].Y <> 0) or (Board.Stats[2].P2 <> 40) then Halt(3);
	if (deltaX <> 3) or (deltaY <> -2) then Halt(4);
	WriteMessageRow('ammo-message', MessageAmmoNotShown, 11);
	Board.Tiles[12][10].Element := E_AMMO;
	Board.Tiles[12][10].Color := $3F;
	deltaX := 3;
	deltaY := -2;
	ElementDefs[E_AMMO].TouchProc(12, 10, 0, deltaX, deltaY);
	if (World.Info.Ammo <> 17) or (Board.Tiles[12][10].Element <> E_EMPTY) or
		(Board.Tiles[12][10].Color <> $3F) then Halt(9);
	if MessageAmmoNotShown or (Board.StatCount <> 2) or
		(Board.Stats[2].P2 <> 40) or (Length(Board.Info.Message) <> 35) then Halt(10);
	if (deltaX <> 3) or (deltaY <> -2) then Halt(11);
	WriteMessageRow('ammo-repeat', MessageAmmoNotShown, 12);

	ResetCase(E_GEM, 0, 7, 100, 50);
	deltaX := -4;
	deltaY := 7;
	ElementDefs[E_GEM].TouchProc(11, 10, 0, deltaX, deltaY);
	if (World.Info.Gems <> 8) or (World.Info.Health <> 101) or (World.Info.Score <> 60) then Halt(5);
	if (Board.Tiles[11][10].Element <> E_EMPTY) or MessageGemNotShown then Halt(6);
	if (Board.StatCount <> 2) or (Board.Stats[2].P2 <> 40) then Halt(7);
	if (deltaX <> -4) or (deltaY <> 7) then Halt(8);
	WriteMessageRow('gem-message', MessageGemNotShown, 11);
	Board.Tiles[12][10].Element := E_GEM;
	Board.Tiles[12][10].Color := $3F;
	deltaX := -4;
	deltaY := 7;
	ElementDefs[E_GEM].TouchProc(12, 10, 0, deltaX, deltaY);
	if (World.Info.Gems <> 9) or (World.Info.Health <> 102) or
		(World.Info.Score <> 70) or (Board.Tiles[12][10].Element <> E_EMPTY) or
		(Board.Tiles[12][10].Color <> $3F) then Halt(12);
	if MessageGemNotShown or (Board.StatCount <> 2) or
		(Board.Stats[2].P2 <> 40) or (Length(Board.Info.Message) <> 21) then Halt(13);
	if (deltaX <> -4) or (deltaY <> 7) then Halt(14);
	WriteMessageRow('gem-repeat', MessageGemNotShown, 12);

	Close(output);
	Dispose(IoTmpBuf);
end.
