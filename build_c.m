function build_c()
%BUILD_C  Generate C from irrigation_step.m (MATLAB Coder). The result is stored in the folder c.
here = fileparts(mfilename('fullpath')); p = field_params(); cfg = coder.config('lib'); cfg.GenCodeOnly = true; cfg.FilePartitionMethod = 'SingleFile'; cfg.SupportNonFinite = false; cfg.GenerateExampleMain = 'DoNotGenerate'; cfg.DynamicMemoryAllocation = 'Off'; cfg.EnableOpenMP = false; cfg.SaturateOnIntegerOverflow = false;
s = single(0); d = tempname; mkdir(d); old = cd(here); c = onCleanup(@() cd(old)); codegen('irrigation_step','-config',cfg,'-d',d,'-args',{single([0;0]),s,true,s,s,single([0 0]),true,s,s,p});
f = [dir(fullfile(d,'*.c'));dir(fullfile(d,'*.h'))]; for i = 1:numel(f), if strcmp(f(i).name,'rtwtypes.h'), continue, end, copyfile(fullfile(d,f(i).name),fullfile(here,'c',f(i).name)); end, rmdir(d,'s'); fprintf('C code written to the folder c.\n');
end
