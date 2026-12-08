// Draws numbers of a No. Series for the API page nextNumbers.
codeunit 50118 "PG Number Mgt"
{
    Access = Internal;

    var
        CountOutOfRangeErr: Label 'count must be between 1 and %1.', Comment = '%1 = the most numbers one call draws';
        MaxCount: Integer;

    procedure Draw(var Request: Record "PG Number Buffer")
    var
        NoSeriesRec: Record "No. Series";
        NoSeries: Codeunit "No. Series";
        Drawn: Code[20];
        i: Integer;
    begin
        MaxCount := 100;
        if Request."Count" = 0 then
            Request."Count" := 1;
        if (Request."Count" < 1) or (Request."Count" > MaxCount) then
            Error(CountOutOfRangeErr, MaxCount);
        NoSeriesRec.Get(Request."Series Code");
        Request.Description := NoSeriesRec.Description;
        Request.Number := '';
        Request.Numbers := '';
        for i := 1 to Request."Count" do begin
            Drawn := NoSeries.GetNextNo(Request."Series Code");
            if i = 1 then begin
                Request.Number := Drawn;
                Request.Numbers := Drawn;
            end else
                Request.Numbers := CopyStr(Request.Numbers + ',' + Drawn, 1, MaxStrLen(Request.Numbers));
        end;
    end;
}
