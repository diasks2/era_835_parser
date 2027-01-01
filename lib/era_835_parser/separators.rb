module Era835Parser
  # The characters an X12 file puts between the elements of a segment, between the components of an element, and
  # after each segment. Each interchange of a file states its own in its first segment (ISA).
  class Separators < Struct.new(:element, :component, :segment)
    # The element separator follows the segment's name. The component separator is the 16th and last element, one
    # character long, and the segment separator comes right after it, before the name of the next segment. The
    # elements are counted because not every sender pads them to their fixed lengths. A header can leave its 16th
    # element out: a ~ with a line break behind it ends the segment.
    INTERCHANGE_HEADER = /
      \bISA(?<element>[^[:alnum:]\ \r\n])
      (?:(?:(?!\k<element>).)*\k<element>){15}
      (?:(?!~\s)(?<component>[^[:alnum:]\s]))?\ *
      (?<segment>[^[:alnum:]\ ])(?=\s*[A-Z][A-Z\d]{1,2}\k<element>)
    /x

    # Each interchange of the text, with its separators.
    def self.by_interchange(text)
      starts = [0]
      text.scan(INTERCHANGE_HEADER) { starts << $~.begin(0) }
      starts.push(text.length).uniq.each_cons(2).map do |from, to|
        interchange = text[from...to]
        [interchange, of(interchange)]
      end
    end

    # A text with no ISA segment, or with one that can't be read, gets the usual separators.
    def self.of(text)
      header = INTERCHANGE_HEADER.match(text) || {}
      new(header[:element] || "*", header[:component] || ":", header[:segment] || "~")
    end
  end
end
