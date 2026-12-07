// Helpers for the API pages productionBoms and productionBomLines.
codeunit 50113 "PG Production BOM Mgt"
{
    Access = Internal;

    // The next free line number of a BOM version: the last + 10000, as the BOM's lines page numbers them.
    procedure NextLineNo(BomNo: Code[20]; VersionCode: Code[20]): Integer
    var
        Line: Record "Production BOM Line";
    begin
        Line.SetRange("Production BOM No.", BomNo);
        Line.SetRange("Version Code", VersionCode);
        if Line.FindLast() then
            exit(Line."Line No." + 10000);
        exit(10000);
    end;
}
