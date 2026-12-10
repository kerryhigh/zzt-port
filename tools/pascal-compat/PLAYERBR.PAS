program PlayerTickMessageBranchProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game, Input;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	timerStatId: integer;
	i: integer;

procedure SetupPlayer;
begin
	WorldCreate;
	Board.Tiles[30][12].Element := Board.Stats[0].Under.Element;
	Board.Tiles[30][12].Color := Board.Stats[0].Under.Color;
	Board.Stats[0].X := 10;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := 0;
	Board.Tiles[10][10].Element := E_PLAYER;
	Board.Tiles[10][10].Color := ElementDefs[E_PLAYER].Color;
	Board.Info.MaxShots := 2;
	Board.Info.TimeLimitSec := 0;
	Board.Info.IsDark := false;
	World.Info.Health := 100;
	World.Info.Ammo := 2;
	World.Info.Torches := 1;
	World.Info.TorchTicks := 0;
	World.Info.EnergizerTicks := 0;
	CurrentTick := 0;
	TickSpeed := 4;
	TickTimeDuration := 4;
	InputDeltaX := 0;
	InputDeltaY := 0;
	InputShiftPressed := false;
	InputShiftAccepted := false;
	InputKeyPressed := #0;
	PlayerDirX := 0;
	PlayerDirY := 0;
	GamePaused := false;
	SoundEnabled := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBlockQueueing := false;
	SoundBuffer := '';
end;

procedure PrintCase(labelText: string);
var
	statX, statY, statP2: integer;
begin
	timerStatId := GetStatIdAt(0, 0);
	statX := -1;
	statY := -1;
	statP2 := -1;
	if timerStatId <> -1 then begin
		statX := Board.Stats[timerStatId].X;
		statY := Board.Stats[timerStatId].Y;
		statP2 := Board.Stats[timerStatId].P2;
	end;
	Write(output, labelText,
		' ', World.Info.Health,
		' ', World.Info.Ammo,
		' ', World.Info.Torches,
		' ', World.Info.TorchTicks,
		' ', World.Info.EnergizerTicks,
		' ', InputDeltaX,
		' ', InputDeltaY,
		' ', Ord(InputShiftPressed),
		' ', Ord(InputKeyPressed),
		' ', PlayerDirX,
		' ', PlayerDirY,
		' ', Ord(MessageNoShootingNotShown),
		' ', Ord(MessageOutOfAmmoNotShown),
		' ', Ord(MessageRoomNotDarkNotShown),
		' ', Ord(MessageOutOfTorchesNotShown),
		' ', Board.StatCount,
		' ', timerStatId,
		' ', statX,
		' ', statY,
		' ', statP2,
		' ', SoundCurrentPriority,
		' ', Length(SoundBuffer),
		' ', Board.Tiles[0][0].Element,
		' ', Length(Board.Info.Message));
	for i := 1 to 58 do begin
		if i <= Length(Board.Info.Message) then
			Write(output, ' ', Ord(Board.Info.Message[i]))
		else
			Write(output, ' 0');
	end;
	WriteLn(output);
	Flush(output);
end;

procedure TryShoot(labelText: string; maxShots, ammo: integer; showMessage: boolean);
begin
	SetupPlayer;
	Board.Info.MaxShots := maxShots;
	World.Info.Ammo := ammo;
	InputShiftPressed := true;
	InputDeltaX := 1;
	if maxShots = 0 then
		MessageNoShootingNotShown := showMessage
	else
		MessageOutOfAmmoNotShown := showMessage;
	ElementDefs[E_PLAYER].TickProc(0);
	PrintCase(labelText);
end;

procedure TryTorch(labelText: string; torchCount, torchTicks: integer;
		isDark, showMessage: boolean);
begin
	SetupPlayer;
	World.Info.Torches := torchCount;
	World.Info.TorchTicks := torchTicks;
	Board.Info.IsDark := isDark;
	if isDark then
		MessageOutOfTorchesNotShown := showMessage
	else
		MessageRoomNotDarkNotShown := showMessage;
	InputKeyPressed := 't';
	ElementDefs[E_PLAYER].TickProc(0);
	PrintCase(labelText);
end;

procedure TryShootWithBullets(labelText: string; mixedSources: boolean);
begin
	SetupPlayer;
	Board.Info.MaxShots := 1;
	if mixedSources then begin
		if not BoardShoot(E_BULLET, 20, 12, 1, 0, SHOT_SOURCE_ENEMY) then
			Halt(101);
		if not BoardShoot(E_BULLET, 20, 14, 1, 0, SHOT_SOURCE_PLAYER) then
			Halt(102);
	end else begin
		if not BoardShoot(E_BULLET, 20, 12, 1, 0, SHOT_SOURCE_ENEMY) then
			Halt(103);
	end;
	InputShiftPressed := true;
	InputDeltaX := 1;
	ElementDefs[E_PLAYER].TickProc(0);
	PrintCase(labelText);
end;

begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	Assign(output, 'PLAYERBR.OUT');
	Rewrite(output);

	TryShoot('no-shoot-message', 0, 2, true);
	TryShoot('no-shoot-hidden', 0, 2, false);
	TryShoot('no-ammo-message', 2, 0, true);
	TryShoot('no-ammo-hidden', 2, 0, false);
	TryTorch('torch-light-message', 1, 0, false, true);
	TryTorch('torch-light-hidden', 1, 0, false, false);
	TryTorch('torch-empty-message', 0, 0, true, true);
	TryTorch('torch-empty-hidden', 0, 0, true, false);
	TryTorch('torch-already-active', 1, 2, true, true);
	TryShootWithBullets('enemy-bullet-ignored', false);
	TryShootWithBullets('mixed-bullet-count-at-limit', true);

	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
