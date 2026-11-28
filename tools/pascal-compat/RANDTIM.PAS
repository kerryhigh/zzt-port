program RandomizeTimeProbe;
uses Dos;
var
	output: text;
procedure Probe(id, targetHour, targetMinute, targetSecond, targetHundredth: word);
var
	beforeHour, beforeMinute, beforeSecond, beforeHundredth: word;
	afterHour, afterMinute, afterSecond, afterHundredth: word;
begin
	SetTime(targetHour, targetMinute, targetSecond, targetHundredth);
	GetTime(beforeHour, beforeMinute, beforeSecond, beforeHundredth);
	Randomize;
	GetTime(afterHour, afterMinute, afterSecond, afterHundredth);
	WriteLn(output, id, ' ', targetHour, ' ', targetMinute, ' ', targetSecond, ' ', targetHundredth,
		' ', beforeHour, ' ', beforeMinute, ' ', beforeSecond, ' ', beforeHundredth,
		' ', afterHour, ' ', afterMinute, ' ', afterSecond, ' ', afterHundredth,
		' ', (RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF));
end;
begin
	Assign(output, 'RNDMTIME.OUT');
	Rewrite(output);
	Probe(1, 0, 0, 0, 0);
	Probe(2, 1, 2, 3, 4);
	Probe(3, 8, 9, 10, 45);
	Probe(4, 8, 9, 10, 46);
	Probe(5, 12, 34, 56, 0);
	Probe(6, 12, 34, 56, 78);
	Probe(7, 23, 59, 58, 90);
	Probe(8, 23, 59, 59, 90);
	Probe(9, 23, 59, 59, 99);
	Probe(10, 0, 0, 0, 1);
	Close(output);
end.
