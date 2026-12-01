program SoundParseProbe;
uses Sounds;
const
	CaseCount = 31;
var
	caseValues: array[1 .. CaseCount] of string[255];
	inputText, parsed: string;
	output: text;
	caseId, i: integer;
begin
	caseValues[1] := '';
	caseValues[2] := 'TC';
	caseValues[3] := 'SC';
	caseValues[4] := 'ID';
	caseValues[5] := 'QE';
	caseValues[6] := 'HF';
	caseValues[7] := 'WG';
	caseValues[8] := '.C';
	caseValues[9] := 'Q..C';
	caseValues[10] := 'T3C';
	caseValues[11] := 'Q333C';
	caseValues[12] := '+++C---C';
	caseValues[13] := '----C++++++C';
	caseValues[14] := 'A!A#B!B#C!C#D!D#E!E#F!F#G!G#';
	caseValues[15] := 'abcdefgh';
	caseValues[16] := 'C!D#E';
	caseValues[17] := 'Xx';
	caseValues[18] := '0123456789';
	caseValues[19] := 'C?D/E G';
	caseValues[20] := 'W....................C';
	caseValues[21] := 'T..........C';
	caseValues[22] := 'D3C';
	caseValues[23] := 'T3.C';
	caseValues[24] := 'C#D!G';
	caseValues[25] := 'C#C';
	caseValues[26] := 'T!C';
	caseValues[27] := '';
	for i := 1 to 127 do
		caseValues[27] := caseValues[27] + 'C';
	caseValues[28] := '';
	for i := 1 to 128 do
		caseValues[28] := caseValues[28] + 'C';
	caseValues[29] := 'C0D#';
	caseValues[29][2] := #0;
	caseValues[30] := ' C';
	caseValues[30][1] := #0;
	caseValues[31] := 'C0D0E';
	caseValues[31][2] := #0;
	caseValues[31][4] := #0;

	{ Restore the original DOS timer vector after unit initialization. The
	  parser probe does not install or compare hardware output. }
	SoundUninstall;
	Assign(output, 'SNDPRB.OUT');
	Rewrite(output);
	for caseId := 1 to CaseCount do begin
		inputText := caseValues[caseId];
		parsed := SoundParse(inputText);
		Write(output, caseId, ' ', Length(inputText));
		for i := 1 to Length(inputText) do
			Write(output, ' ', Ord(inputText[i]));
		Write(output, ' ', Length(parsed));
		for i := 1 to Length(parsed) do
			Write(output, ' ', Ord(parsed[i]));
		WriteLn(output);
	end;
	Close(output);
end.
