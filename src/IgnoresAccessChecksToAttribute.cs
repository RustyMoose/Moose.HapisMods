// We compile against publicized copies of the game's assemblies (unprivate-dependencies.sh).
// Unity's Mono never enforced member visibility at runtime, but the new engine runs on CoreCLR,
// which does: touching a member that is private in the real assembly throws
// MethodAccessException/FieldAccessException when the method is JIT-compiled. CoreCLR skips
// those checks for any assembly named in an [IgnoresAccessChecksTo] on the calling assembly.
// The attribute isn't in the BCL - the runtime matches it by name - so each assembly declares
// its own copy. Directory.Build.targets compiles this file into every project under src/ and
// emits one attribute per publicized assembly.

namespace System.Runtime.CompilerServices;

[AttributeUsage(AttributeTargets.Assembly, AllowMultiple = true)]
internal sealed class IgnoresAccessChecksToAttribute : Attribute
{
    public IgnoresAccessChecksToAttribute(string assemblyName)
    {
        AssemblyName = assemblyName;
    }

    public string AssemblyName { get; }
}
