#!/usr/bin/env python3
# VS CEE PEE PEE GENERATES OVER 5 GB OF .pdb GARBAGE
# TO COMPILE A 200 MB EXECUTABLE!!!!!
# ??????????????
# ???????????????????????????????????????????

import os
from pathlib import Path

out_dir = Path("out")
targets_path = out_dir / "Directory.Build.targets"

cores = os.cpu_count() or 4
cg_threads = 2 if cores >= 8 else 1
threads_budget = max(1, cores - max(2, cores // 8))
max_processes = max(1, threads_budget // cg_threads)

targets_content = f"""<Project>
  <PropertyGroup>
    <TelegramBuildMP Condition="'$(TELEGRAM_BUILD_MP)' != ''">$(TELEGRAM_BUILD_MP)</TelegramBuildMP>
    <TelegramBuildMP Condition="'$(TelegramBuildMP)' == ''">{max_processes}</TelegramBuildMP>
    <TelegramBuildCGThreads Condition="'$(TELEGRAM_BUILD_CGTHREADS)' != ''">$(TELEGRAM_BUILD_CGTHREADS)</TelegramBuildCGThreads>
    <TelegramBuildCGThreads Condition="'$(TelegramBuildCGThreads)' == ''">{cg_threads}</TelegramBuildCGThreads>
  </PropertyGroup>
  <ItemDefinitionGroup>
    <ClCompile>
      <DebugInformationFormat>None</DebugInformationFormat>
      <MultiProcessorCompilation>false</MultiProcessorCompilation>
      <!-- Peak compiler threads = MP * CGThreads, budgeted to {threads_budget} of {cores} logical cores. Each /MP process holds its own PCH copy, so RAM scales with MP. Override with TELEGRAM_BUILD_MP / TELEGRAM_BUILD_CGTHREADS. -->
      <AdditionalOptions>%(AdditionalOptions) /MP$(TelegramBuildMP) /cgthreads$(TelegramBuildCGThreads)</AdditionalOptions>
    </ClCompile>
    <Link>
      <GenerateDebugInformation>false</GenerateDebugInformation>
      <AdditionalOptions>%(AdditionalOptions) /DEBUG:NONE</AdditionalOptions>
    </Link>
  </ItemDefinitionGroup>
</Project>
"""

if targets_path.exists():
    print(f"{targets_path} already exists, leaving it unchanged.")
else:
    out_dir.mkdir(exist_ok=True)
    targets_path.write_text(targets_content, encoding="utf-8", newline="\n")
    print(f"Created {targets_path} (MP={max_processes}, cgthreads={cg_threads}, {threads_budget}/{cores} logical cores).")
