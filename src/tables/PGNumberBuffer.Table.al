// One request for numbers of a No. Series, as the API page nextNumbers takes and answers it. Temporary: nothing is
// stored; the numbers come from the No. Series itself.
table 50103 "PG Number Buffer"
{
    Caption = 'powerGate Number';
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Series Code"; Code[20]) { Caption = 'Series Code'; }
        field(2; Number; Code[20]) { Caption = 'Number'; }
        field(3; "Count"; Integer) { Caption = 'Count'; }
        field(4; Numbers; Text[2048]) { Caption = 'Numbers'; }
        field(5; Description; Text[100]) { Caption = 'Description'; }
    }

    keys
    {
        key(PK; "Series Code") { Clustered = true; }
    }
}
