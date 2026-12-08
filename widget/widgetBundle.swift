//
//  widgetBundle.swift
//  widget
//
//  Created by jhchoo on 12/9/26.
//

import WidgetKit
import SwiftUI

@main
struct widgetBundle: WidgetBundle {
    var body: some Widget {
        widget()
        widgetControl()
        widgetLiveActivity()
        ClockLiveActivity()
    }
}
