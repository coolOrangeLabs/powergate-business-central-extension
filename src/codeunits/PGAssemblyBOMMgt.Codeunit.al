// Helpers for the API page assemblyBomComponents.
codeunit 50117 "PG Assembly BOM Mgt"
{
    Access = Internal;

    // The next free line number of an item's assembly BOM: the last + 10000, as the Assembly BOM page numbers them.
    procedure NextLineNo(ParentItemNo: Code[20]): Integer
    var
        Component: Record "BOM Component";
    begin
        Component.SetRange("Parent Item No.", ParentItemNo);
        if Component.FindLast() then
            exit(Component."Line No." + 10000);
        exit(10000);
    end;
}
