// One record link (Type Link) of one item, as the API page items({id})/links shows it. Temporary: the rows are
// read from and written to Record Link by "PG Item Link Mgt". A link is known by its description.
table 50101 "PG Item Link Buffer"
{
    Caption = 'powerGate Item Link';
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item Id"; Guid) { Caption = 'Item Id'; }
        field(2; Description; Text[250]) { Caption = 'Description'; }
        field(3; "Item No."; Code[20]) { Caption = 'Item No.'; }
        field(4; Url; Text[2048]) { Caption = 'URL'; }
        field(5; "Link Id"; Integer) { Caption = 'Link Id'; }
    }

    keys
    {
        key(PK; "Item Id", Description) { Clustered = true; }
    }
}
