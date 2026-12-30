@main struct DesignInteractionTests {
    static func main() {
        precondition(BMDesignInteraction.swipeDelta(x:20,y:0,predictedX:20)==0)
        precondition(BMDesignInteraction.swipeDelta(x:-30,y:2,predictedX:-140)==1)
        precondition(BMDesignInteraction.swipeDelta(x:30,y:2,predictedX:140)==(-1))
        precondition(BMDesignInteraction.swipeDelta(x:30,y:2,predictedX:31)==0)
        precondition(BMDesignInteraction.swipeDelta(x:-100,y:25,predictedX:-100)==1)
        precondition(BMDesignInteraction.swipeDelta(x:-100,y:90,predictedX:-180)==0)
        precondition(BMDesignInteraction.swipeDelta(x:0,y:100,predictedX:0)==0)
        precondition(BMDesignInteraction.swipeDelta(x:30,y:0,predictedX:-140)==0)
        precondition(BMDesignInteraction.bounded(0,delta:-1,count:20)==0)
        precondition(BMDesignInteraction.bounded(19,delta:1,count:20)==19)
        precondition(BMDesignInteraction.wrapped(19,delta:1,count:20)==0)
        precondition(BMDesignInteraction.wrapped(0,delta:-1,count:20)==19)
        let saved = 4
        var draft = saved
        for _ in 0..<50 { draft = BMDesignInteraction.bounded(draft,delta:1,count:20) }
        precondition(saved==4 && draft==19)
        draft=saved
        precondition(draft==4)
        print("14 design interaction checks passed")
    }
}
