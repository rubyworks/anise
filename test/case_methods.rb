testcase Anise::Annotative::Methods do

  context "method_annotation" do

    test "annotates the next method defined" do
      c = Class.new do
        extend Anise::Annotative::Methods
        def self.doc(string)
          method_annotation(:doc=>string)
        end
        doc "See what I mean?"
        def see; end
        def other; end
      end
      c.ann(:see, :doc).assert == "See what I mean?"
      c.ann(:other).assert == {}
    end

    test "several can wait for the same method" do
      c = Class.new do
        extend Anise::Annotative::Methods
        def self.doc(s);  method_annotation(:doc=>s); end
        def self.req(s);  method_annotation(:req=>s); end
        doc "d"
        req "r"
        def a; end
      end
      c.ann(:a).assert == {:doc=>"d", :req=>"r"}
    end

    test "an attribute counts as the next method" do
      c = Class.new do
        extend Anise::Annotative::Methods
        def self.req(val)
          method_annotation(:req=>val)
        end
        req ['x', 'y']
        attr :b
      end
      c.ann(:b, :req).assert == ['x', 'y']
    end

    test "with a block, the block is called and nothing is annotated" do
      c = Class.new do
        extend Anise::Annotative::Methods
        def self.list
          @list ||= []
        end
        def self.doc(string)
          method_annotation do |method|
            list << [method, string]
          end
        end
        doc "See here!"
        def see; end
      end
      c.list.assert == [[:see, "See here!"]]
      c.ann(:see).assert == {}
    end

    test "classes do not share what is waiting" do
      a = Class.new do
        extend Anise::Annotative::Methods
        method_annotation(:doc=>"for a")
      end
      b = Class.new do
        extend Anise::Annotative::Methods
        def x; end
      end
      b.ann(:x).assert == {}
      a.class_eval{ def y; end }
      a.ann(:y, :doc).assert == "for a"
    end

  end

  context "method_annotator" do

    test "defines the class method for you" do
      c = Class.new do
        extend Anise::Annotative::Methods
        method_annotator :doc
        doc "a-okay captain"
        def x; end
      end
      c.ann(:x, :doc).assert == "a-okay captain"
    end

    test "several arguments are kept as an array" do
      c = Class.new do
        extend Anise::Annotative::Methods
        method_annotator :req
        req 's', 't'
        def b; end
      end
      c.ann(:b).assert == {:req=>['s', 't']}
    end

  end

  context "method_added" do

    test "a class's own method_added works alongside, if it calls super" do
      c = Class.new do
        def self.method_added(name)
          (@added ||= []) << name
          super
        end
        def self.added; @added; end
        extend Anise::Annotative::Methods
        method_annotator :doc
        doc "x"
        def x; end
      end
      c.added.assert == [:x]
      c.ann(:x, :doc).assert == "x"
    end

  end

end
