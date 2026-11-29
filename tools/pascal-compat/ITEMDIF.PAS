program ItemTouchDifferentialProbe;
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

procedure ResetCase(element: byte; ammo, gems, health, score: integer);
	begin
		BoardCreate;
		GameStateElement := E_PLAYER;
		World.Info.Ammo := ammo;
		World.Info.Gems := gems;
		World.Info.Health := health;
		World.Info.Score := score;
		Board.Tiles[10][10].Element := element;
		Board.Tiles[10][10].Color := $2F;
		MessageAmmoNotShown := false;
		MessageGemNotShown := false;
		SoundBlockQueueing := false;
		SoundCurrentPriority := -1;
		SoundIsPlaying := false;
		SoundBuffer := '';
		SoundBufferPos := 1;
		deltaX := 0;
		deltaY := 0;
	end;

procedure WriteTouchRow(labelText: string; messageFlag: boolean);
	begin
		Write(output, labelText, ' ', World.Info.Ammo, ' ', World.Info.Gems, ' ',
			World.Info.Health, ' ', World.Info.Score, ' ',
			Ord(Board.Tiles[10][10].Element), ' ', Ord(Board.Tiles[10][10].Color), ' ',
			Ord(messageFlag), ' ', SoundCurrentPriority, ' ', Length(SoundBuffer));
		for i := 1 to 8 do begin
			if i <= Length(SoundBuffer) then
				Write(output, ' ', Ord(SoundBuffer[i]))
			else
				Write(output, ' 0');
		end;
		WriteLn(output, ' ', deltaX, ' ', deltaY);
		Flush(output);
	end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	TickTimeDuration := 4;
	Assign(output, 'ITEMDIF.OUT');
	Rewrite(output);
	New(IoTmpBuf);
	WorldCreate;
	GameStateElement := E_PLAYER;
	DebugEnabled := false;
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';

	ResetCase(E_AMMO, 7, 0, 100, 50);
	ElementDefs[E_AMMO].TouchProc(10, 10, 0, deltaX, deltaY);
	if (World.Info.Ammo <> 12) or (Board.Tiles[10][10].Element <> E_EMPTY) then Halt(1);
	WriteTouchRow('ammo', MessageAmmoNotShown);

	ResetCase(E_AMMO, 32765, 0, 100, 50);
	ElementDefs[E_AMMO].TouchProc(10, 10, 0, deltaX, deltaY);
	if (World.Info.Ammo <> -32766) or (Board.Tiles[10][10].Element <> E_EMPTY) then Halt(2);
	WriteTouchRow('ammo-overflow', MessageAmmoNotShown);

	ResetCase(E_GEM, 0, 7, 100, 50);
	ElementDefs[E_GEM].TouchProc(10, 10, 0, deltaX, deltaY);
	if (World.Info.Gems <> 8) or (World.Info.Health <> 101) or
		(World.Info.Score <> 60) or (Board.Tiles[10][10].Element <> E_EMPTY) then Halt(3);
	WriteTouchRow('gem', MessageGemNotShown);

	ResetCase(E_GEM, 0, 32767, -2, 32760);
	ElementDefs[E_GEM].TouchProc(10, 10, 0, deltaX, deltaY);
	if (World.Info.Gems <> -32768) or (World.Info.Health <> 0) or
		(World.Info.Score <> -32766) or (Board.Tiles[10][10].Element <> E_EMPTY) then Halt(4);
	WriteTouchRow('gem-overflow', MessageGemNotShown);

	Close(output);
	Dispose(IoTmpBuf);
end.
