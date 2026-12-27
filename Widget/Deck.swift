import SwiftUI
import WidgetKit
import ActivityKit

struct Entry: TimelineEntry { let date: Date }
struct Provider: TimelineProvider {
    func placeholder(in context: Context)->Entry {Entry(date:Date())}
    func getSnapshot(in context: Context,completion:@escaping(Entry)->Void){completion(placeholder(in:context))}
    func getTimeline(in context: Context,completion:@escaping(Timeline<Entry>)->Void){
        completion(Timeline(entries:[placeholder(in:context)],policy:.never))
    }
}
struct Quick: Widget {
    let kind="BuckMeQuick"
    var body:some WidgetConfiguration {
        StaticConfiguration(kind:kind,provider:Provider()){_ in
            ShortcutView()
        }.configurationDisplayName("Buck Me").description("Open your cards or activity.").supportedFamilies([.systemMedium,.accessoryCircular])
    }
}
struct ShortcutView:View {
    @Environment(\.widgetFamily) var family
    @ViewBuilder var links:some View {
        if family == .accessoryCircular {Image(systemName:"creditcard.fill").widgetURL(URL(string:"buckme://cards"))}
        else {
            VStack(alignment:.leading,spacing:18){
                Text("Buck Me").font(.largeTitle.bold().italic()).foregroundStyle(.white)
                HStack(spacing:18){
                    Link("Cards",destination:URL(string:"buckme://cards")!)
                    Link("Activity",destination:URL(string:"buckme://activity")!)
                    Link("People",destination:URL(string:"buckme://people")!)
                }.font(.headline).foregroundStyle(.yellow)
            }.padding(8)
        }
    }
    var body:some View {
        if #available(iOS 17.0,*) {links.containerBackground(for:.widget){Color.indigo}}
        else {links.background(Color.indigo)}
    }
}
struct Live: Widget {
    var body:some WidgetConfiguration {
        ActivityConfiguration(for:GoalStatus.self){ context in
            VStack(alignment:.leading){
                Text("Buck Me · Savings goal  \(context.state.percent)%").bold()
                ProgressView(value:Double(context.state.percent),total:100).tint(.purple)
            }.padding().widgetURL(URL(string:"buckme://cards"))
        } dynamicIsland:{ context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading){Text("Buck Me")}
                DynamicIslandExpandedRegion(.trailing){Text("\(context.state.percent)%")}
                DynamicIslandExpandedRegion(.bottom){ProgressView(value:Double(context.state.percent),total:100).tint(.purple)}
            } compactLeading:{Image(systemName:"target")} compactTrailing:{Text("\(context.state.percent)%")} minimal:{Image(systemName:"target")}
            .widgetURL(URL(string:"buckme://cards"))
        }
    }
}
@main struct Deck:WidgetBundle {
    var body:some Widget {Quick();Live()}
}
