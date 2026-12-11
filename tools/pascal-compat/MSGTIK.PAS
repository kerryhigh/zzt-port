program MessageTimerTickProbe;
uses Crt, Video, GameVars, Elements, Game;
const
	MessageCellEventCapacity = 512;
type
	TMessageCellEvent = record
		X, Y, Color, Character: integer;
	end;
var
	output: text;
	cellOutput: text;
	MessageRowChars: array[0..59] of byte;
	MessageRowColors: array[0..59] of byte;
	MessageCellEvents: array[1..MessageCellEventCapacity] of TMessageCellEvent;
	MessageCellEventCount: integer;
	MessageCellEventOverflow: boolean;
{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
var
	i, cell: integer;
begin
	if y = 24 then
		for i := 1 to Length(text) do begin
			cell := x + i - 1;
			if (cell >= 0) and (cell < 60) then begin
				MessageRowChars[cell] := Ord(text[i]);
				MessageRowColors[cell] := color;
				if MessageCellEventCount < MessageCellEventCapacity then begin
					MessageCellEventCount := MessageCellEventCount + 1;
					MessageCellEvents[MessageCellEventCount].X := cell;
					MessageCellEvents[MessageCellEventCount].Y := y;
					MessageCellEvents[MessageCellEventCount].Color := color;
					MessageCellEvents[MessageCellEventCount].Character := Ord(text[i]);
				end else
					MessageCellEventOverflow := true;
			end;
		end;
end;
{$F-}

procedure ClearCapturedRow;
var
	i: integer;
begin
	for i := 0 to 59 do begin
		MessageRowChars[i] := 0;
		MessageRowColors[i] := 0;
	end;
	MessageCellEventCount := 0;
	MessageCellEventOverflow := false;
end;

procedure SetupTimer(ticks: integer; messageText: string; currentStat: integer;
	timerX, timerY: integer; addLaterStat: boolean);
var
	timerStat: integer;
begin
	BoardCreate;
	ClearCapturedRow;
	TickTimeDuration := 0;
	DisplayMessage(ticks, messageText);
	timerStat := GetStatIdAt(0, 0);
	if timerStat < 1 then Halt(1);
	if (timerX <> 0) or (timerY <> 0) then begin
		Board.Tiles[Board.Stats[timerStat].X][Board.Stats[timerStat].Y]
			:= Board.Stats[timerStat].Under;
		Board.Stats[timerStat].X := timerX;
		Board.Stats[timerStat].Y := timerY;
		Board.Stats[timerStat].Under := Board.Tiles[timerX][timerY];
		Board.Tiles[timerX][timerY].Element := E_MESSAGE_TIMER;
		Board.Tiles[timerX][timerY].Color := 0;
	end;
	if addLaterStat then
		AddStat(20, 10, E_OBJECT, ElementDefs[E_OBJECT].Color, 1, StatTemplateDefault);
	CurrentStatTicked := currentStat;
end;

procedure WriteSnapshot(caseId: string; timerX, timerY: integer);
var
	timerStat, i, messageLength: integer;
begin
	timerStat := GetStatIdAt(timerX, timerY);
	if timerStat > 0 then
		Write(output, caseId, ' ', Board.StatCount, ' ', CurrentStatTicked, ' ',
			Length(Board.Info.Message), ' ', Board.Stats[timerStat].P2)
	else
		Write(output, caseId, ' ', Board.StatCount, ' ', CurrentStatTicked, ' ',
			Length(Board.Info.Message), ' -1');
	Write(output, ' ', Board.Tiles[0][0].Element, ' ', Board.Tiles[0][0].Color,
		' ', Board.Tiles[1][0].Element, ' ', Board.Tiles[1][0].Color);
	messageLength := Length(Board.Info.Message);
	for i := 1 to 10 do
		if i <= messageLength then
			Write(output, ' ', Ord(Board.Info.Message[i]))
		else
			Write(output, ' -1');
	for i := 0 to 59 do
		Write(output, ' ', MessageRowChars[i], ' ', MessageRowColors[i]);
	WriteLn(output);
	Flush(output);
	Write(cellOutput, caseId, ' ', MessageCellEventCount, ' ', Ord(MessageCellEventOverflow));
	for i := 1 to MessageCellEventCount do
		with MessageCellEvents[i] do
			Write(cellOutput, ' ', X, ' ', Y, ' ', Color, ' ', Character);
	WriteLn(cellOutput);
	Flush(cellOutput);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := CaptureWrite;
	TickSpeed := 4;
	WorldCreate;
	Assign(output, 'MSGTIK.OUT');
	Rewrite(output);
	Assign(cellOutput, 'MSGCEL.OUT');
	Rewrite(cellOutput);

	SetupTimer(3, 'AB', 1, 0, 0, false);
	ElementDefs[E_MESSAGE_TIMER].TickProc(1);
	WriteSnapshot('hold', 0, 0);

	SetupTimer(1, 'LAST', 1, 0, 0, false);
	ElementDefs[E_MESSAGE_TIMER].TickProc(1);
	WriteSnapshot('expire-current', 0, 0);

	SetupTimer(1, 'MID', 2, 0, 0, true);
	ElementDefs[E_MESSAGE_TIMER].TickProc(1);
	WriteSnapshot('expire-before', 0, 0);

	SetupTimer(2, 'HOLD', 1, 1, 0, false);
	ElementDefs[E_MESSAGE_TIMER].TickProc(1);
	WriteSnapshot('nonzero-x', 1, 0);

	SetupTimer(-1, 'WRAP', 1, 0, 0, false);
	ElementDefs[E_MESSAGE_TIMER].TickProc(1);
	WriteSnapshot('byte-wrap', 0, 0);

	SetupTimer(2, 'SIDE', 1, 0, 1, false);
	ElementDefs[E_MESSAGE_TIMER].TickProc(1);
	WriteSnapshot('zero-x-side-y', 0, 1);

	SetupTimer(0, 'ZERO', 1, 0, 0, false);
	ElementDefs[E_MESSAGE_TIMER].TickProc(1);
	WriteSnapshot('zero-wrap', 0, 0);

	{ Replacing an active message first removes its timer and redraws the border. }
	SetupTimer(3, 'OLD', 1, 0, 0, false);
	ClearCapturedRow;
	DisplayMessage(200, 'NEW');
	WriteSnapshot('replace', 0, 0);

	{ An empty display request removes the active timer but retains its message text. }
	SetupTimer(3, 'OLD', 1, 0, 0, false);
	ClearCapturedRow;
	DisplayMessage(0, '');
	WriteSnapshot('clear', 0, 0);

	Close(output);
	Close(cellOutput);
end.
