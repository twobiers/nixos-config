# Agent skills in ~/.agents/skills, the shared location coding agents such as
# opencode read. Each skill is linked file by file, so skills installed by
# hand next to them stay untouched.
{ config, lib, ... }:
{
  options.my.agentSkills.enable = lib.mkEnableOption "agent skills in ~/.agents/skills";

  config = lib.mkIf config.my.agentSkills.enable {
    home.file.".agents/skills" = {
      source = ./skills;
      recursive = true;
    };
  };
}
