% function t=ConvertInTable(S)
%%This code extarcts the max min std mean for the required parameter and
%%finally can be stored in xlsx file

F=[];
F=GlidEvnt;
F.Duration=(diff(F.Limits,1,2));
F.Hour=hour(F.Limits(:,1)/3600/24+Swift.Info.BinFiles(1).TStart);
F=rmfield(F,'Limits');
f=fields(F);
for n=1:length(f)
    eval(sprintf('V=F.%s;',f{n}));
    if size(V,1)==1
        V=V';
        eval(sprintf('F.%s=[];',f{n}));
        eval(sprintf('F.%s=V;',f{n}));
    end
end

t=struct2table(F);
Outputvariable=t.Properties.VariableNames;
Tabmean=varfun(@nanmean,t,'InputVariables',Outputvariable,'GroupingVariables',{'State'});
Tabstd=varfun(@nanstd,t,'InputVariables',Outputvariable,'GroupingVariables',{'State'});
Tabmin=varfun(@min,t,'InputVariables',Outputvariable,'GroupingVariables',{'State'});
Tabmax=varfun(@max,t,'InputVariables',Outputvariable,'GroupingVariables',{'State'});

writetable(Tabmean, 'Tabmean.xlsx');
writetable(Tabstd, 'Tabstd.xlsx');
writetable(Tabmin, 'Tabmin.xlsx');
writetable(Tabmax, 'Tabmax.xlsx');