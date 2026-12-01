program OopTextWindowDispatchProbe;
uses Crt, Video, GameVars, Elements, Game, Oop, TxtWind;
const
	CaseCount = 7;
var
	output: text;
	caseId, position, i, lengthValue, timerId: integer;
	script: string[160];
	capturedTitle: string[50];
	titleWriteCount: integer;

{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
var
	charIndex, offset: integer;
begin
	for charIndex := 1 to Length(text) do begin
		if (x + charIndex - 1 < 80) and (y < 25) then begin
			offset := (y * 80 + x + charIndex - 1) * 2;
			VideoProbeScreen[offset] := Ord(text[charIndex]);
			VideoProbeScreen[offset + 1] := color;
		end;
	end;
	if (y = TextWindowY + 1) and (color = $1E)
		and (x > TextWindowX + 2) and (Length(text) > 1) then begin
		capturedTitle := text;
		titleWriteCount := titleWriteCount + 1;
	end;
end;
{$F-}

procedure InstallScript;
begin
	case caseId of
		1: script := #13;
		2: script := 'One line' + #13;
		3: script := 'First line' + #13 + 'Second line' + #13;
		4: script := '@Custom title' + #13 + 'First line' + #13 + 'Second line' + #13;
		5: script := '@' + #13 + 'First line' + #13 + 'Second line' + #13;
		6: script := '!MISSING;Click' + #13 + 'Second line' + #13;
		7: script := '!GO;Click' + #13 + 'Second line' + #13
			+ ':GO' + #13 + '#CYCLE 13' + #13 + '#END' + #13;
	end;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
end;

procedure RunCase;
begin
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 3;
	Board.Stats[1].DataPos := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $2A;
	TickTimeDuration := 0;
	InstallScript;
	position := 0;
	TextWindowProbeInputEnabled := true;
	TextWindowProbeInputStep := 0;
	titleWriteCount := 0;
	capturedTitle := '';
	for i := 0 to 3999 do VideoProbeScreen[i] := 0;
	capturedTitle := '';
	titleWriteCount := 0;
	VideoProbeEnabled := true;
	OopExecute(1, position, 'Scroll');
	if Board.StatCount > 1 then timerId := 2 else timerId := -1;

	{ Fixed-width records make the direct oracle easy to compare with production. }
	Write(output, caseId, ' ', position, ' ', Board.Stats[1].Cycle, ' ');
	if titleWriteCount > 0 then Write(output, 1) else Write(output, 0);
	Write(output, ' ', Length(capturedTitle));
	for i := 1 to 50 do begin
		if i <= Length(capturedTitle) then Write(output, ' ', Ord(capturedTitle[i]))
		else Write(output, ' 0');
	end;
	if Length(Board.Info.Message) > 0 then begin
		Write(output, ' 1 ', Board.Stats[timerId].P2 * (TickTimeDuration + 1),
			' ', Length(Board.Info.Message));
		lengthValue := Length(Board.Info.Message);
	end else begin
		Write(output, ' 0 -1 0');
		lengthValue := 0;
	end;
	for i := 1 to 50 do begin
		if i <= lengthValue then Write(output, ' ', Ord(Board.Info.Message[i]))
		else Write(output, ' 0');
	end;
	WriteLn(output);
	if Board.Stats[1].Data <> nil then
		FreeMem(Board.Stats[1].Data, Board.Stats[1].DataLen);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := CaptureWrite;
	TextWindowInit(5, 3, 50, 18);
	TickSpeed := 4;
	Assign(output, 'OOPWIN.OUT');
	Rewrite(output);
	for caseId := 1 to CaseCount do RunCase;
	Close(output);
	Dispose(IoTmpBuf);
end.
