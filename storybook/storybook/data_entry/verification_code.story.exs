defmodule ArcoLive.Storybook.VerificationCode do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_verification_code/1
  def container, do: {:div, class: "ar-storybook-input-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        description: "单个原生输入框提供短信自动填充、粘贴和完整键盘支持",
        attributes: %{
          name: "code",
          label: "Verification code",
          hint: "Enter the 6-digit code sent to your phone.",
          on_change: "change",
          on_finish: "finish"
        }
      },
      %Variation{
        id: :initial_value,
        description: "验证码是字符串，前导零会完整保留",
        attributes: %{
          name: "initial_code",
          label: "Initial value",
          value: "012345",
          on_change: "change",
          on_finish: "finish"
        }
      },
      %Variation{
        id: :four_digits,
        attributes: %{
          name: "pin",
          label: "4-digit PIN",
          length: 4,
          value: "01",
          required: true
        }
      },
      %Variation{
        id: :masked,
        description: "掩码只改变视觉单元，原生表单值保持完整",
        attributes: %{
          name: "masked_code",
          label: "Masked",
          value: "123456",
          masked: true,
          on_change: "change"
        }
      },
      %Variation{
        id: :alphanumeric,
        description: "字母数字格式会过滤空格和标点",
        attributes: %{
          name: "license",
          label: "Alphanumeric code",
          format: "alphanumeric",
          value: "A1B2C3",
          input_mode: "text",
          autocomplete: "off"
        }
      },
      %Variation{
        id: :text,
        description: "文本格式支持非空白 Unicode 字符",
        attributes: %{
          name: "text_code",
          label: "Unicode text",
          format: "text",
          length: 4,
          value: "好A1B",
          autocomplete: "off"
        }
      },
      %Variation{
        id: :separators,
        description: "每三个字符显示一个分组分隔符",
        attributes: %{
          name: "grouped_code",
          label: "Grouped code",
          value: "123456789",
          length: 9,
          separator: "-",
          separator_every: 3,
          on_change: "change"
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.VerificationCode.verification_code_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "size_#{size}",
                label: String.capitalize(size),
                value: "123456",
                size: size
              }
            }
          end
      },
      %VariationGroup{
        id: :states,
        description: "禁用、只读、必填、警告和错误状态",
        variations: [
          %Variation{
            id: :disabled,
            attributes: %{
              name: "disabled",
              label: "Disabled",
              value: "123456",
              disabled: true
            }
          },
          %Variation{
            id: :readonly,
            attributes: %{
              name: "readonly",
              label: "Readonly",
              value: "123456",
              readonly: true
            }
          },
          %Variation{
            id: :required,
            attributes: %{
              name: "required",
              label: "Required complete code",
              required: true,
              hint: "Native validation requires all six characters."
            }
          },
          %Variation{
            id: :warning,
            attributes: %{
              name: "warning",
              label: "Warning",
              value: "123",
              status: "warning"
            }
          },
          %Variation{
            id: :error,
            attributes: %{
              name: "error",
              label: "Verification code",
              value: "123456",
              error: "The code is invalid or has expired."
            }
          }
        ]
      },
      %Variation{
        id: :custom_label,
        description: "没有可见标签时仍提供可访问名称",
        attributes: %{
          name: "accessible_code",
          input_label: "Six digit verification code",
          value: "123"
        }
      }
    ]
  end
end
