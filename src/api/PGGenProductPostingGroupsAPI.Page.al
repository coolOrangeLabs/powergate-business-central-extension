// api/coolorange/powergate/v1.0/companies({id})/genProductPostingGroups: a read-only lookup API v2.0 does not have.
page 50107 "PG GenProductPostingGroups API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'genProductPostingGroup';
    EntitySetName = 'genProductPostingGroups';
    SourceTable = "Gen. Product Posting Group";
    ODataKeyFields = SystemId;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field(code; Rec.Code) { Caption = 'Code'; }
                field(description; Rec.Description) { Caption = 'Description'; }
            }
        }
    }
}
