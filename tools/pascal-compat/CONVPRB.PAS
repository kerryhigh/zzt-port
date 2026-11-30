program ConveyorTickProbe;
uses Crt, Video, GameVars, Elements, Game;
type
	TConveyorDrawWrite = record
		X, Y, Color, TextLength, Character: integer;
	end;
const
	ConveyorDrawWriteCapacity = 16;
var
	conveyorDrawCaptureEnabled: boolean;
	conveyorDrawWriteCount: integer;
	conveyorDrawWriteOverflow: boolean;
	conveyorDrawWrites: array[1..ConveyorDrawWriteCapacity] of TConveyorDrawWrite;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
var
	writeIndex: integer;
begin
	if not conveyorDrawCaptureEnabled then
		exit;
	if (Length(text) <> 1) or (conveyorDrawWriteCount >= ConveyorDrawWriteCapacity) then begin
		conveyorDrawWriteOverflow := true;
		exit;
	end;
	Inc(conveyorDrawWriteCount);
	writeIndex := conveyorDrawWriteCount;
	conveyorDrawWrites[writeIndex].X := x;
	conveyorDrawWrites[writeIndex].Y := y;
	conveyorDrawWrites[writeIndex].Color := color;
	conveyorDrawWrites[writeIndex].TextLength := Length(text);
	conveyorDrawWrites[writeIndex].Character := Ord(text[1]);
end;
{$F-}
const
	RingX: array[0..7] of integer = (-1, 0, 1, 1, 1, 0, -1, -1);
	RingY: array[0..7] of integer = (1, 1, 1, 0, -1, -1, -1, 0);
var
	output: text;
	i, statId: integer;

procedure InitStat(statId: integer);
begin
	Board.Stats[statId].Follower := -1;
	Board.Stats[statId].Leader := -1;
	Board.Stats[statId].Under.Element := E_EMPTY;
	Board.Stats[statId].Under.Color := $70;
end;

procedure SetupConveyorTick(caseId: integer);
var
	ringIndex: integer;
	conveyorElement, boulderIndex, x, y: integer;
begin
	BoardCreate;
	FillChar(Board.Stats[0], SizeOf(Board.Stats[0]) * 3, 0);
	for statId := 0 to 2 do
		InitStat(statId);
	CurrentTick := 0;
	conveyorElement := E_CONVEYOR_CW;
	boulderIndex := 0;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := ElementDefs[conveyorElement].Cycle;
	Board.Tiles[10][10].Element := conveyorElement;
	Board.Tiles[10][10].Color := $07;
	for ringIndex := 0 to 7 do begin
		x := 10 + RingX[ringIndex];
		y := 10 + RingY[ringIndex];
		Board.Tiles[x][y].Element := E_EMPTY;
		Board.Tiles[x][y].Color := $70;
	end;
	case caseId of
		1: begin
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Element := E_BOULDER;
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Color := $1E;
		end;
		2: begin
			conveyorElement := E_CONVEYOR_CCW;
			Board.Tiles[10][10].Element := conveyorElement;
			Board.Stats[1].Cycle := ElementDefs[conveyorElement].Cycle;
			boulderIndex := 7;
			Board.Tiles[10 + RingX[boulderIndex]][10 + RingY[boulderIndex]].Element := E_BOULDER;
			Board.Tiles[10 + RingX[boulderIndex]][10 + RingY[boulderIndex]].Color := $2E;
		end;
		3: begin
			Board.StatCount := 2;
			Board.Stats[2].X := 10 + RingX[0];
			Board.Stats[2].Y := 10 + RingY[0];
			Board.Stats[2].Cycle := ElementDefs[E_BOMB].Cycle;
			Board.Stats[2].P1 := 2;
			Board.Stats[2].P2 := 3;
			Board.Stats[2].P3 := 4;
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Element := E_BOMB;
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Color := $2A;
		end;
		4: begin
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Element := E_BOULDER;
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Color := $1E;
			Board.Tiles[10 + RingX[1]][10 + RingY[1]].Element := E_SOLID;
			Board.Tiles[10 + RingX[1]][10 + RingY[1]].Color := $1F;
		end;
		5: begin
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Element := E_BOULDER;
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Color := $1E;
			Board.Tiles[10 + RingX[7]][10 + RingY[7]].Element := E_SOLID;
			Board.Tiles[10 + RingX[7]][10 + RingY[7]].Color := $0B;
		end;
		6: begin
			for ringIndex := 0 to 7 do begin
				x := 10 + RingX[ringIndex];
				y := 10 + RingY[ringIndex];
				Board.Tiles[x][y].Element := E_SOLID;
				Board.Tiles[x][y].Color := $10 + ringIndex;
			end;
		end;
		7: begin
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Element := E_BOULDER;
			Board.Tiles[10 + RingX[0]][10 + RingY[0]].Color := $1E;
			Board.Tiles[10 + RingX[1]][10 + RingY[1]].Element := E_BOULDER;
			Board.Tiles[10 + RingX[1]][10 + RingY[1]].Color := $2E;
		end;
	end;
end;

procedure CaptureConveyorTick(caseId: integer);
var
	conveyorElement: integer;
begin
	conveyorDrawWriteCount := 0;
	conveyorDrawWriteOverflow := false;
	conveyorDrawCaptureEnabled := true;
	conveyorElement := Board.Tiles[10][10].Element;
	ElementDefs[conveyorElement].TickProc(1);
	conveyorDrawCaptureEnabled := false;
end;

procedure WriteConveyorTick(caseId, direction: integer);
var
	ringIndex, x, y: integer;
begin
	Write(output, 'conveyor-tick ', caseId, ' ', direction, ' ', Board.StatCount);
	for statId := 0 to 2 do
		with Board.Stats[statId] do
			Write(output, ' ', X, ' ', Y, ' ', StepX, ' ', StepY, ' ', Cycle,
				' ', P1, ' ', P2, ' ', P3, ' ', Follower, ' ', Leader,
				' ', Under.Element, ' ', Under.Color, ' ', DataPos, ' ', DataLen);
	Write(output, ' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color);
	for ringIndex := 0 to 7 do begin
		x := 10 + RingX[ringIndex];
		y := 10 + RingY[ringIndex];
		Write(output, ' ', Board.Tiles[x][y].Element, ' ', Board.Tiles[x][y].Color);
	end;
	Write(output, ' ', Ord(conveyorDrawWriteOverflow), ' ', conveyorDrawWriteCount);
	for ringIndex := 1 to ConveyorDrawWriteCapacity do
		if ringIndex <= conveyorDrawWriteCount then
			with conveyorDrawWrites[ringIndex] do
				Write(output, ' ', X, ' ', Y, ' ', Color, ' ', TextLength, ' ', Character)
		else
			Write(output, ' -1 -1 -1 -1 -1');
	WriteLn(output);
end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	TickTimeDuration := 4;
	New(IoTmpBuf);
	WorldCreate;
	Assign(output, 'CONVPRB.OUT');
	Rewrite(output);

	for i := 1 to 7 do begin
		SetupConveyorTick(i);
		CaptureConveyorTick(i);
		if i = 2 then
			WriteConveyorTick(i, -1)
		else
			WriteConveyorTick(i, 1);
	end;

	Close(output);
	Dispose(IoTmpBuf);
end.
