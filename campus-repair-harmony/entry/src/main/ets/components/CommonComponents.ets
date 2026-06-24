import { Colors } from '../utils/Colors';

// 表单区块容器组件
@Component
export struct FormSection {
  @Prop title: string = '';
  @Prop icon: string = '';

  build() {
    Column() {
      Row() {
        Text(this.icon)
          .fontSize(16)
        Text(this.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Colors.TextPrimary)
          .margin({ left: 8 })
      }
      .margin({ bottom: 12 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Colors.CardBackground)
    .borderRadius(16)
    .margin({ top: 12, left: 16, right: 16 })
    .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })
  }
}

// 输入框行组件
@Component
export struct LabeledInput {
  @Prop label: string = '';
  @Prop placeholder: string = '';
  @Link value: string;
  @Prop inputType: InputType = InputType.Normal;
  @Prop labelWidth: number = 60;

  build() {
    Row() {
      Text(this.label)
        .fontSize(14)
        .fontColor(Colors.TextSecondary)
        .width(this.labelWidth)
      TextInput({ placeholder: this.placeholder, text: this.value })
        .layoutWeight(1)
        .height(40)
        .backgroundColor(Colors.InputBackground)
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        .type(this.inputType)
        .onChange((value: string) => {
          this.value = value;
        })
    }
    .width('100%')
    .margin({ bottom: 12 })
  }
}

// 带图标输入框组件
@Component
export struct IconInputField {
  @Prop icon: string = '';
  @Prop placeholder: string = '';
  @Link value: string;
  @Prop inputType: InputType = InputType.Normal;

  build() {
    Row() {
      Text(this.icon)
        .fontSize(18)
        .margin({ right: 8 })
      TextInput({ placeholder: this.placeholder, text: this.value })
        .layoutWeight(1)
        .height(44)
        .backgroundColor(Colors.InputBackground)
        .borderRadius(22)
        .padding({ left: 16, right: 16 })
        .placeholderColor(Colors.Placeholder)
        .type(this.inputType)
        .onChange((value: string) => {
          this.value = value;
        })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }
}

// 错误消息组件
@Component
export struct ErrorMessage {
  @Prop message: string = '';

  build() {
    Row() {
      Text('⚠️')
        .fontSize(14)
        .fontColor(Colors.Error)
      Text(this.message)
        .fontSize(14)
        .fontColor(Colors.Error)
        .margin({ left: 4 })
    }
    .width('100%')
    .padding({ left: 16 })
  }
}

// 加载指示器组件
@Component
export struct LoadingIndicator {
  @Prop message: string = '加载中...';
  @Prop color: string = Colors.Secondary;

  build() {
    Column() {
      LoadingProgress()
        .width(50)
        .height(50)
        .color(this.color)
      Text(this.message)
        .fontSize(14)
        .fontColor(Colors.TextSecondary)
        .margin({ top: 16 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}

// 选择卡片组件
@Component
export struct SelectableCard {
  @Prop label: string = '';
  @Prop icon: string = '';
  @Prop selected: boolean = false;
  @Prop selectedColor: string = Colors.Primary;
  onSelected: () => void = () => {};

  build() {
    Column() {
      Text(this.icon)
        .fontSize(24)
      Text(this.label)
        .fontSize(14)
        .fontColor(this.selected ? '#FFFFFF' : Colors.TextSecondary)
        .margin({ top: 4 })
    }
    .width(80)
    .height(70)
    .backgroundColor(this.selected ? this.selectedColor : Colors.InputBackground)
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .border({ width: this.selected ? 2 : 0, color: this.selectedColor })
    .onClick(() => {
      this.onSelected();
    })
  }
}

// 渐变头部组件
@Component
export struct GradientHeader {
  @Prop title: string = '';
  showBack: boolean = true;
  onBack: () => void = () => {};

  build() {
    Column() {
      Row() {
        if (this.showBack) {
          Row() {
            Text('←')
              .fontSize(22)
              .fontColor('#FFFFFF')
          }
          .width(36)
          .height(36)
          .backgroundColor('rgba(255,255,255,0.2)')
          .borderRadius(18)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.onBack();
          })
        }

        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ left: this.showBack ? 12 : 0 })

        Blank()
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 12 })
    }
    .width('100%')
    .linearGradient(Colors.GradientPrimary)
  }
}