<#--
Licensed to the Apache Software Foundation (ASF) under one
or more contributor license agreements.  See the NOTICE file
distributed with this work for additional information
regarding copyright ownership.  The ASF licenses this file
to you under the Apache License, Version 2.0 (the
"License"); you may not use this file except in compliance
with the License.  You may obtain a copy of the License at

http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing,
software distributed under the License is distributed on an
"AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
KIND, either express or implied.  See the License for the
specific language governing permissions and limitations
under the License.
-->

<#-- NOTE: this template is used for the orderstatus screen in ecommerce AND for order notification emails through the OrderNoticeEmail.ftl file -->
<#-- the "urlPrefix" value will be prepended to URLs by the ofbizUrl transform if/when there is no "request" object in the context -->
<#if baseEcommerceSecureUrl??><#assign urlPrefix = baseEcommerceSecureUrl/></#if>
<#if (orderHeader.externalId)?? && (orderHeader.externalId)?has_content >
  <#assign externalOrder = "(" + orderHeader.externalId + ")"/>
</#if>

    <div class="card">
      <div class="card-header">
        <strong>
          ${uiLabelMap.OrderOrder}
        </strong>
        <#if orderHeader?has_content>
          <a href="<@ofbizUrl fullPath="true">orderstatus?orderId=${orderHeader.orderId}</@ofbizUrl>">
            ${orderHeader.orderId}
          </a>
        </#if>
        <#-- CHECKME: this does not work, insufficient permissions? -->
        <#--${uiLabelMap.CommonInformation}
        <#if (orderHeader.orderId)??>
          ${externalOrder!} [ <a href="<@ofbizUrl fullPath="true">order.pdf?orderId=${(orderHeader.orderId)!}</@ofbizUrl>"
              target="_BLANK" class="btn btn-sm">PDF</a> ]
        </#if>-->
      </div>
      <div class="card-body">
        <#-- placing customer information -->
        <ul class="list-unstyled">
          <#if localOrderReadHelper?? && orderHeader?has_content>
            <#assign displayParty = localOrderReadHelper.getPlacingParty()!/>
            <#if displayParty?has_content>
              <#assign displayPartyNameResult = dispatcher.runSync("getPartyNameForDate", Static["org.apache.ofbiz.base.util.UtilMisc"].toMap("partyId", displayParty.partyId, "compareDate", orderHeader.orderDate, "userLogin", userLogin))/>
            </#if>
            <li>
              ${uiLabelMap.PartyName} :
              ${(displayPartyNameResult.fullName)?default("[Name Not Found]")}
            </li>
          </#if>
          <#-- order status information -->
          <li>
            ${uiLabelMap.CommonStatus} :
            <#if orderHeader?has_content>
              ${localOrderReadHelper.getStatusString(locale)}
            <#else>
              ${uiLabelMap.OrderNotYetOrdered}
              <div id="long-description" class="mt-3">
                <a target="_blank" href="<@ofbizUrl>guarantee</@ofbizUrl>">${uiLabelMap.EcommerceGuarantee}</a>
              </div>
            </#if>
          </li>
          <#-- ordered date -->
          <#if orderHeader?has_content>
            <li>
              ${uiLabelMap.CommonDate} :
              ${orderHeader.orderDate.toString()}
            </li>
          </#if>
          <#if distributorId??>
            <li>
              ${uiLabelMap.OrderDistributor} :
              ${distributorId}
            </li>
          </#if>
        </ul>
      </div>
    </div>

    <div class="card">
      <#if paymentMethods?has_content || paymentMethodType?has_content || billingAccount?has_content>
        <#-- order payment info -->
        <div class="card-header">
          <strong>${uiLabelMap.AccountingPaymentInformation}</strong>
        </div>
        <#-- offline payment address infomation :: change this to use Company's address -->
        <div class="card-body">
          <ul class="list-unstyled">
            <#if !paymentMethod?has_content && paymentMethodType?has_content>
              <li>
                <#if "EXT_OFFLINE" == paymentMethodType.paymentMethodTypeId>
                  <strong>${uiLabelMap.AccountingOfflinePayment}</strong><br><br>
                  <#if orderHeader?has_content && paymentAddress?has_content>
                    ${uiLabelMap.OrderSendPaymentTo}:<br>
                    <#if paymentAddress.toName?has_content>${paymentAddress.toName}<br></#if>
                    <#if paymentAddress.attnName?has_content>${uiLabelMap.CommonAttn}: ${paymentAddress.attnName}<br></#if>
                    ${setContextField("postalAddress", paymentAddress)}
                    ${screens.render("component://party/widget/partymgr/PartyScreens.xml#postalAddressHtmlFormatter")}<br>
                    <em>${uiLabelMap.EcommerceBeSureToIncludeYourOrderNb}</em>
                  </#if>
                <#else>
                  <#assign outputted = true>
                  <strong>${paymentMethodType.get("description",locale)}</strong>
                </#if>
              </li>
            </#if>
            <#if paymentMethods?has_content>
              <#list paymentMethods as paymentMethod>
                <#if "CREDIT_CARD" == paymentMethod.paymentMethodTypeId>
                  <#assign creditCard = paymentMethod.getRelatedOne("CreditCard", false)>
                  <#assign formattedCardNumber = Static["org.apache.ofbiz.party.contact.ContactHelper"].formatCreditCard(creditCard)>
                <#elseif "GIFT_CARD" == paymentMethod.paymentMethodTypeId>
                  <#assign giftCard = paymentMethod.getRelatedOne("GiftCard", false)>
                <#elseif "EFT_ACCOUNT" == paymentMethod.paymentMethodTypeId>
                  <#assign eftAccount = paymentMethod.getRelatedOne("EftAccount", false)>
                </#if>
                <#-- credit card info -->
                <#if "CREDIT_CARD" == paymentMethod.paymentMethodTypeId && creditCard?has_content>
                  <#if outputted?default(false)></#if>
                  <#assign pmBillingAddress = creditCard.getRelatedOne("PostalAddress", false)!>
                  <li>
                    <ul class="list-unstyled">
                      <li> ${uiLabelMap.AccountingCreditCard}
                        <#if creditCard.companyNameOnCard?has_content>${creditCard.companyNameOnCard}</#if>
                        <#if creditCard.titleOnCard?has_content>${creditCard.titleOnCard}</#if>
                        ${creditCard.firstNameOnCard}
                        <#if creditCard.middleNameOnCard?has_content>${creditCard.middleNameOnCard}</#if>
                        ${creditCard.lastNameOnCard}
                        <#if creditCard.suffixOnCard?has_content>${creditCard.suffixOnCard}</#if>
                      </li>
                      <li>${formattedCardNumber}</li>
                    </ul>
                  </li>
                  <#-- Gift Card info -->
                <#elseif "GIFT_CARD" == paymentMethod.paymentMethodTypeId && giftCard?has_content>
                  <#if outputted?default(false)></#if>
                  <#if giftCard?has_content && giftCard.cardNumber?has_content>
                    <#assign pmBillingAddress = giftCard.getRelatedOne("PostalAddress", false)!>
                    <#assign giftCardNumber = "">
                    <#assign pcardNumber = giftCard.cardNumber>
                    <#if pcardNumber?has_content>
                      <#assign psize = pcardNumber?length - 4>
                      <#if 0 < psize>
                        <#list 0 .. psize-1 as foo>
                          <#assign giftCardNumber = giftCardNumber + "*">
                        </#list>
                        <#assign giftCardNumber = giftCardNumber + pcardNumber[psize .. psize + 3]>
                      <#else>
                        <#assign giftCardNumber = pcardNumber>
                      </#if>
                    </#if>
                  </#if>
                  <li>
                    ${uiLabelMap.AccountingGiftCard}
                    ${giftCardNumber}
                  </li>
                  <#-- EFT account info -->
                <#elseif "EFT_ACCOUNT" == paymentMethod.paymentMethodTypeId && eftAccount?has_content>
                  <#if outputted?default(false)></#if>
                  <#assign pmBillingAddress = eftAccount.getRelatedOne("PostalAddress", false)!>
                  <li>
                    <ul class="list-unstyled">
                      <li>
                        ${uiLabelMap.AccountingEFTAccount}
                        ${eftAccount.nameOnAccount!}
                      </li>
                      <li>
                        <#if eftAccount.companyNameOnAccount?has_content>${eftAccount.companyNameOnAccount}</#if>
                      </li>
                      <li>
                        ${uiLabelMap.AccountingBank}: ${eftAccount.bankName}, ${eftAccount.routingNumber}
                      </li>
                      <li>
                        ${uiLabelMap.AccountingAccount} #: ${eftAccount.accountNumber}
                      </li>
                    </ul>
                  </li>
                </#if>
                <#if pmBillingAddress?has_content>
                  <li>
                    <ul class="list-unstyled">
                      <li>
                        <#if pmBillingAddress.toName?has_content>${uiLabelMap.CommonTo}: ${pmBillingAddress.toName}</#if>
                      </li>
                      <li>
                        <#if pmBillingAddress.attnName?has_content>${uiLabelMap.CommonAttn}: ${pmBillingAddress.attnName}</#if>
                      </li>
                      <li>
                        ${setContextField("postalAddress", pmBillingAddress)}
                        ${screens.render("component://party/widget/partymgr/PartyScreens.xml#postalAddressHtmlFormatter")}
                      </li>
                    </ul>
                  </li>
                </#if>
                <#assign outputted = true>
              </#list>
            </#if>
            <#-- billing account info -->
            <#if billingAccount?has_content>
              <#if outputted?default(false)></#if>
              <#assign outputted = true>
              <li>
                ${uiLabelMap.AccountingBillingAccount}
                #${billingAccount.billingAccountId!} - ${billingAccount.description!}
              </li>
            </#if>
            <#if (customerPoNumberSet?has_content)>
              <li>
                ${uiLabelMap.OrderPurchaseOrderNumber}
                <#list customerPoNumberSet as customerPoNumber>
                  ${customerPoNumber!}
                </#list>
              </li>
            </#if>
          </ul>
          <#if (orderHeader.orderId)?exists && paymentMethodType.paymentMethodTypeId == "EXT_OFFLINE">
            <span class="text-muted text-xs">*** 2D barkod za plaćanje ***</span><br>
            <#include "../includes/barcode2d.ftl">
          </#if>
        </div>
      </#if>
    </div>

  <div class="card">
    <#if orderItemShipGroups?has_content>
      <div class="card-header">
        <strong>${uiLabelMap.OrderShippingInformation}</strong>
      </div>
      <div class="card-body">
      <#-- shipping address -->
      <#assign groupIdx = 0>
      <#list orderItemShipGroups as shipGroup>
        <#if orderHeader?has_content>
          <#assign shippingAddress = shipGroup.getRelatedOne("PostalAddress", false)!>
          <#assign groupNumber = shipGroup.shipGroupSeqId!>
        <#else>
          <#assign shippingAddress = cart.getShippingAddress(groupIdx)!>
          <#assign groupNumber = groupIdx + 1>
        </#if>
        <ul class="list-unstyled">
          <#if shippingAddress?has_content>
            <li>
              <ul class="list-unstyled">
                <li>
                  <#if shippingAddress.toName?has_content><strong>${shippingAddress.toName}</strong></#if>
                </li>
                <li>
                  <#if shippingAddress.attnName?has_content>${uiLabelMap.CommonAttn}: ${shippingAddress.attnName}</#if>
                </li>
                <li>
                  ${setContextField("postalAddress", shippingAddress)}
                  ${screens.render("component://party/widget/partymgr/PartyScreens.xml#postalAddressHtmlFormatter")}
                </li>
              </ul>
            </li>
          </#if>
          <li>
            <ul class="list-unstyled">
              <li>
                <br>${uiLabelMap.OrderMethod}:<br>
                <#if orderHeader?has_content>
                  <#assign shipmentMethodType = shipGroup.getRelatedOne("ShipmentMethodType", false)!>
                  <#assign carrierPartyId = shipGroup.carrierPartyId!>
                <#else>
                  <#assign shipmentMethodType = cart.getShipmentMethodType(groupIdx)!>
                  <#assign carrierPartyId = cart.getCarrierPartyId(groupIdx)!>
                </#if>
                <#--<#if carrierPartyId?? && carrierPartyId != "_NA_">${carrierPartyId!}</#if>-->
                <strong>${(shipmentMethodType.description)?default("N/A")}</strong>
              </li>
              <li>
                <#if shippingAccount??>${uiLabelMap.AccountingUseAccount}: ${shippingAccount}</#if>
              </li>
            </ul>
          </li>
          <#-- shipping instructions -->
          <#if orderHeader?has_content>
            <#assign shippingInstructions = shipGroup.shippingInstructions!>
          <#else>
            <#assign shippingInstructions =  cart.getShippingInstructions(groupIdx)!>
          </#if>
          <#if shippingInstructions?has_content>
            <li>
              <br>${uiLabelMap.OrderInstructions}:<br>
                <em>${shippingInstructions}</em>
            </li>
          </#if>
          <#-- gift settings -->
          <#if orderHeader?has_content>
            <#assign isGift = shipGroup.isGift?default("N")>
            <#assign giftMessage = shipGroup.giftMessage!>
          <#else>
            <#assign isGift = cart.getIsGift(groupIdx)?default("N")>
            <#assign giftMessage = cart.getGiftMessage(groupIdx)!>
          </#if>
          <#if productStore.showCheckoutGiftOptions! != "N">
            <li>
              ${uiLabelMap.OrderGift}?
              <#if "N" == isGift?default("N")>${uiLabelMap.OrderThisIsNotGift}.</#if>
              <#if "Y" == isGift?default("N")>${uiLabelMap.OrderThisIsGift}.</#if>
            </li>
            <#if giftMessage?has_content>
              <li>
                ${uiLabelMap.OrderGiftMessage} ${giftMessage}
              </li>
            </#if>
          </#if>
          <#if shipGroup_has_next></#if>
        </ul>
        <#assign groupIdx = groupIdx + 1>
      </#list><#-- end list of orderItemShipGroups -->
      </div>
    </#if>
  </div>

