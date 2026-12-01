program DoorProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	doorSoundOutput: text;
	doorTextOutput: text;
	blackKeyTextOutput: text;
	keyTouchTextOutput: text;
	key, wrongKey, deltaX, deltaY: integer;
	targetHeld, wrongHeld: integer;
	doorSoundCase: integer;
	doorTextCase: integer;
	blackKeyTextCase: integer;
	keyTouchTextCase: integer;

procedure ResetDoorSound;
begin
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
end;

procedure WriteDoorSoundCase(keyIndex, opened: integer);
	var
		i: integer;
	begin
		Inc(doorSoundCase);
		Write(doorSoundOutput, 'door-sound ', doorSoundCase, ' ', keyIndex, ' ', opened, ' ',
			Board.Tiles[10][10].Element, ' ', World.Info.Gems, ' ', Ord(World.Info.Keys[keyIndex]), ' ',
			Length(Board.Info.Message), ' ', SoundCurrentPriority, ' ', Length(SoundBuffer));
		for i := 1 to 14 do begin
			if i <= Length(SoundBuffer) then
				Write(doorSoundOutput, ' ', Ord(SoundBuffer[i]))
			else
				Write(doorSoundOutput, ' 0');
		end;
		WriteLn(doorSoundOutput);
	end;

procedure WriteDoorTextCase(keyIndex, opened: integer);
	var
		i: integer;
	begin
		Inc(doorTextCase);
		Write(doorTextOutput, 'door-text ', doorTextCase, ' ', keyIndex, ' ', opened, ' ', Length(Board.Info.Message));
		for i := 1 to 58 do
			if i <= Length(Board.Info.Message) then
				Write(doorTextOutput, ' ', Ord(Board.Info.Message[i]))
			else
				Write(doorTextOutput, ' 0');
		WriteLn(doorTextOutput);
	end;

procedure WriteBlackKeyTextCase(duplicate, element: integer);
	var
		i: integer;
	begin
		Inc(blackKeyTextCase);
		Write(blackKeyTextOutput, 'black-key-text ', blackKeyTextCase, ' ', duplicate, ' ', World.Info.Gems,
			' ', element, ' ', Length(Board.Info.Message));
		for i := 1 to 58 do
			if i <= Length(Board.Info.Message) then
				Write(blackKeyTextOutput, ' ', Ord(Board.Info.Message[i]))
			else
				Write(blackKeyTextOutput, ' 0');
		WriteLn(blackKeyTextOutput);
	end;

procedure WriteKeyTouchTextCase(keyIndex, duplicate: integer);
	var
		i, keyOwned: integer;
	begin
		Inc(keyTouchTextCase);
		keyOwned := 0;
		if keyIndex = 0 then begin
			if World.Info.Gems div 256 <> 0 then keyOwned := 1
		end else if World.Info.Keys[keyIndex] then keyOwned := 1;
		Write(keyTouchTextOutput, 'key-text ', keyTouchTextCase, ' ', keyIndex, ' ', duplicate, ' ',
			World.Info.Gems, ' ', Board.Tiles[10][10].Element, ' ', keyOwned, ' ', Length(Board.Info.Message));
		for i := 1 to 58 do
			if i <= Length(Board.Info.Message) then
				Write(keyTouchTextOutput, ' ', Ord(Board.Info.Message[i]))
			else
				Write(keyTouchTextOutput, ' 0');
		Write(keyTouchTextOutput, ' ', SoundCurrentPriority, ' ', Ord(SoundIsPlaying), ' ', Length(SoundBuffer));
		for i := 1 to 20 do
			if i <= Length(SoundBuffer) then
				Write(keyTouchTextOutput, ' ', Ord(SoundBuffer[i]))
			else
				Write(keyTouchTextOutput, ' -1');
		WriteLn(keyTouchTextOutput);
	end;

procedure RunKeyTouchMessageCases;
begin
	for key := 0 to 7 do begin
		WorldCreate;
		if key = 0 then World.Info.Gems := 1 else World.Info.Gems := 42;
		Board.Tiles[10][10].Element := E_KEY;
		Board.Tiles[10][10].Color := key;
		deltaX := 0;
		deltaY := 0;
		ResetDoorSound;
		ElementDefs[E_KEY].TouchProc(10, 10, 0, deltaX, deltaY);
		WriteKeyTouchTextCase(key, 0);

		WorldCreate;
		if key = 0 then begin
			World.Info.Gems := 257
		end else begin
			World.Info.Gems := 42;
			World.Info.Keys[key] := true;
		end;
		Board.Tiles[10][10].Element := E_KEY;
		Board.Tiles[10][10].Color := key;
		deltaX := 0;
		deltaY := 0;
		ResetDoorSound;
		ElementDefs[E_KEY].TouchProc(10, 10, 0, deltaX, deltaY);
		WriteKeyTouchTextCase(key, 1);
	end;
end;

procedure RunBlackCase(gems, expectedElement, expectedGems: integer);
begin
	WorldCreate;
	World.Info.Gems := gems;
	Board.Tiles[10][10].Element := E_DOOR;
	Board.Tiles[10][10].Color := $00;
	deltaX := 0;
	deltaY := 0;
	ResetDoorSound;
	ElementDefs[E_DOOR].TouchProc(10, 10, 0, deltaX, deltaY);
	if Board.Tiles[10][10].Element <> expectedElement then Halt(1);
	if World.Info.Gems <> expectedGems then Halt(2);
	WriteLn(output, 'black ', gems, ' ', Board.Tiles[10][10].Element, ' ', World.Info.Gems);
	if expectedElement = E_EMPTY then begin
		WriteDoorTextCase(0, 1);
		WriteDoorSoundCase(0, 1)
	end else begin
		WriteDoorTextCase(0, 0);
		WriteDoorSoundCase(0, 0);
	end;
end;

procedure RunBlackKeyPickup;
begin
	WorldCreate;
	World.Info.Gems := 1;
	deltaX := 0;
	deltaY := 0;
	Board.Tiles[10][10].Element := E_KEY;
	Board.Tiles[10][10].Color := 0;
	ElementDefs[E_KEY].TouchProc(10, 10, 0, deltaX, deltaY);
	if World.Info.Gems <> 257 then Halt(9);
	if Board.Tiles[10][10].Element <> E_EMPTY then Halt(10);
	WriteLn(output, 'black-key pickup 1 ', World.Info.Gems, ' ', Board.Tiles[10][10].Element);
	WriteBlackKeyTextCase(0, Board.Tiles[10][10].Element);

	Board.Tiles[11][10].Element := E_KEY;
	Board.Tiles[11][10].Color := 0;
	ElementDefs[E_KEY].TouchProc(11, 10, 0, deltaX, deltaY);
	if World.Info.Gems <> 257 then Halt(11);
	if Board.Tiles[11][10].Element <> E_KEY then Halt(12);
	WriteLn(output, 'black-key duplicate ', World.Info.Gems, ' ', Board.Tiles[11][10].Element);
	WriteBlackKeyTextCase(1, Board.Tiles[11][10].Element);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	TickTimeDuration := 4;
	Assign(output, 'DOORPRB.OUT');
	Rewrite(output);
	Assign(doorSoundOutput, 'DOORSND.OUT');
	Rewrite(doorSoundOutput);
	Assign(doorTextOutput, 'DOORTXT.OUT');
	Rewrite(doorTextOutput);
	Assign(blackKeyTextOutput, 'BLKKEY.OUT');
	Rewrite(blackKeyTextOutput);
	Assign(keyTouchTextOutput, 'KEYTXT.OUT');
	Rewrite(keyTouchTextOutput);
	doorSoundCase := 0;
	doorTextCase := 0;
	blackKeyTextCase := 0;
	keyTouchTextCase := 0;

	RunBlackCase(1, E_DOOR, 1);
	RunBlackCase(257, E_EMPTY, 1);
	RunBlackCase(513, E_EMPTY, 1);
	RunBlackKeyPickup;
	RunKeyTouchMessageCases;

	for key := 1 to 7 do begin
		wrongKey := (key mod 7) + 1;
		WorldCreate;
		World.Info.Gems := 1;
		World.Info.Keys[wrongKey] := true;
		Board.Tiles[10][10].Element := E_DOOR;
		Board.Tiles[10][10].Color := key * 16;
		deltaX := 0;
		deltaY := 0;
		ResetDoorSound;
		ElementDefs[E_DOOR].TouchProc(10, 10, 0, deltaX, deltaY);
		if Board.Tiles[10][10].Element <> E_DOOR then Halt(3);
		if not World.Info.Keys[wrongKey] then Halt(4);
		WriteLn(output, 'color ', key, ' wrong ', Board.Tiles[10][10].Element, ' ', World.Info.Gems);
		WriteDoorTextCase(key, 0);
		WriteDoorSoundCase(key, 0);

		World.Info.Keys[key] := true;
		ResetDoorSound;
		ElementDefs[E_DOOR].TouchProc(10, 10, 0, deltaX, deltaY);
		if Board.Tiles[10][10].Element <> E_EMPTY then Halt(5);
		if World.Info.Keys[key] then Halt(6);
		if not World.Info.Keys[wrongKey] then Halt(7);
		if World.Info.Gems <> 1 then Halt(8);
		targetHeld := 0;
		wrongHeld := 0;
		if World.Info.Keys[key] then targetHeld := 1;
		if World.Info.Keys[wrongKey] then wrongHeld := 1;
		WriteLn(output, 'color ', key, ' match ', Board.Tiles[10][10].Element, ' ',
			World.Info.Gems, ' ', targetHeld, ' ', wrongHeld);
		WriteDoorTextCase(key, 1);
		WriteDoorSoundCase(key, 1);
	end;
	Close(output);
	Close(doorSoundOutput);
	Close(doorTextOutput);
	Close(blackKeyTextOutput);
	Close(keyTouchTextOutput);
end.
