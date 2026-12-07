// "powerGate Setup" (search for it in Business Central): the values powerGate's Business Central connection asks
// for - the tenant, the environment and the company's id - and the address of the API this extension adds.
// Nothing here is stored; the page only reads.
page 50109 "PG powerGate Setup"
{
    PageType = Card;
    Caption = 'powerGate Setup';
    UsageCategory = Administration;
    ApplicationArea = All;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            group(Connection)
            {
                Caption = 'For the Business Central connection in powerGate';
                field(TenantId; TenantId) { Caption = 'Microsoft Entra tenant'; ToolTip = 'The tenant id powerGate asks for.'; }
                field(EnvironmentName; EnvironmentName) { Caption = 'Environment'; ToolTip = 'The environment name powerGate asks for.'; }
                field(CompanyName; CurrentCompanyName) { Caption = 'Company'; ToolTip = 'The company you are signed in to.'; }
                field(CompanyId; CompanyId) { Caption = 'Company id'; ToolTip = 'The company id powerGate asks for.'; }
            }
            group(Addresses)
            {
                Caption = 'Addresses';
                field(PowerGateApi; PowerGateApiUrl) { Caption = 'powerGate API'; ToolTip = 'The address of this extension''s API for this company.'; }
                field(StandardApi; StandardApiUrl) { Caption = 'Standard API v2.0'; ToolTip = 'The address of Business Central''s standard API for this company.'; }
                field(ExtensionVersion; ExtensionVersion) { Caption = 'Extension version'; ToolTip = 'The version of the coolOrange powerGate extension.'; }
            }
        }
    }

    var
        TenantId: Text;
        EnvironmentName: Text;
        CurrentCompanyName: Text;
        CompanyId: Text;
        PowerGateApiUrl: Text;
        StandardApiUrl: Text;
        ExtensionVersion: Text;
        ApiRootTxt: Label 'https://api.businesscentral.dynamics.com/v2.0/%1/%2/api/', Locked = true;

    trigger OnOpenPage()
    var
        Company: Record Company;
        AzureADTenant: Codeunit "Azure AD Tenant";
        EnvironmentInformation: Codeunit "Environment Information";
        Info: ModuleInfo;
        Root: Text;
    begin
        TenantId := AzureADTenant.GetAadTenantId();
        EnvironmentName := EnvironmentInformation.GetEnvironmentName();
        CurrentCompanyName := CompanyName();
        if Company.Get(CompanyName()) then
            CompanyId := Format(Company.Id, 0, 4).ToLower();
        Root := StrSubstNo(ApiRootTxt, TenantId, EnvironmentName);
        PowerGateApiUrl := Root + 'coolorange/powergate/v1.0/companies(' + CompanyId + ')';
        StandardApiUrl := Root + 'v2.0/companies(' + CompanyId + ')';
        NavApp.GetCurrentModuleInfo(Info);
        ExtensionVersion := Format(Info.AppVersion());
    end;
}
