/+
should be equivalent (but simpler to call) as the ruby program:
#!/usr/bin/env ruby
`xinput`.force_encoding('UTF-8').each_line.map do |l|
#  l.match(/HID 05f3:0007.*?id=(\d+?)\s.*/) ||
#    l.match(/Apple Inc. Apple Keyboard.*?id=(\d+?)\s.*/) ||
    m = l.strip.match(/ZSA Technology Labs ErgoDox EZ Keyboard\s*id=(\d+).*/)
    m = l.strip.match(/ZSA Technology Labs ErgoDox EZ\s*id=(\d+).*/)
    puts "#{l} -> #{m}"
    m
end.compact.each do |i|
  id = i[1]
  command = "xkbcomp -i #{id} -I$HOME/.xkb ~/.xkb/keymap/kinesis $DISPLAY 2> /dev/null"
  command = "xkbcomp -v -i #{id} -I$HOME/.xkb ~/.xkb/keymap/kinesis $DISPLAY"
  puts "settings keyboard settings for #{i[0]} with #{command}"
  if !system(command)
    puts "Problems with #{command}"
  end
end
+/

import std.algorithm : filter, map;
import std.array : array, replace, split;
import std.conv : text;
import std.exception : enforce;
import std.functional : not;
import std.process : environment, execute;
import std.range : empty;
import std.regex : matchFirst, regex;
import std.stdio : writeln;
import std.string : strip, join;

int main(string[] args)
{
    auto xinputResult = execute(["xinput"]);
    (xinputResult.status == 0).enforce();
    foreach (id; xinputResult.output.split("\n").map!((line) {
            return line.replace("↳", "")
            .strip.matchFirst(regex("ZSA Technology Labs ErgoDox EZ\\s*id=(?P<id>\\d+).*"));
        })
            .filter!(not!empty)
            .map!(match => match["id"]))
    {
        auto command = [
            "xkbcomp", "-i", id, i"-I$(environment["HOME"])/.xkb".text,
            i"$(environment["HOME"])/.xkb/keymap/kinesis".text,
            i"$(environment["DISPLAY"])".text
        ];
        writeln("Running ", command.join(" "));
        auto xkbcompResult = execute(command);
        //(xkbcompResult.status == 0).enforce("Cannot execute xkbcomResult");
        xkbcompResult.output.writeln;
    }
    return 0;
}
