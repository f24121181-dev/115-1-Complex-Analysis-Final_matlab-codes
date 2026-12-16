Toolbox reference: https://tobydriscoll.net/project/sc-toolbox/

Command line code to generate coordinate lines in the rectangle:
p = polygon([1+i -1+i -1-i 1-i]);f = hplmap(p);axis([-1.5 1.5 -1.5 1.5]), hold on
plot(f);
