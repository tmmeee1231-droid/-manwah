using UnrealBuildTool;

public class ManwDragonWarriors : ModuleRules
{
    public ManwDragonWarriors(ReadOnlyTargetRules Target) : base(Target)
    {
        PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
        PublicDependencyModuleNames.AddRange(new string[]
        {
            "Core", "CoreUObject", "Engine", "InputCore",
            "EnhancedInput", "GameplayTasks", "Niagara"
        });
    }
}
